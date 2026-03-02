"""
GrantTrack Algorand Smart Contract (PyTeal)
============================================
Escrow-based milestone funding contract.

Flow:
  1. Sponsor calls fund_escrow() → locks ALGO in smart contract
  2. For each milestone: mentor/oracle calls release_milestone()
     → sends milestone amount to student wallet
  3. Each release is independently verifiable on-chain
"""

from pyteal import *


def grant_escrow_contract():
    """
    Stateful Smart Contract for milestone-based grant fund escrow.

    Global State (max 6 key-value pairs):
      - sponsor_address   : bytes  — who funded the grant
      - student_address   : bytes  — who receives funds
      - total_funding     : uint64 — total ALGO locked (in microALGO)
      - milestone_1_amt   : uint64 — amount for Ideation milestone
      - milestone_2_amt   : uint64 — amount for Prototype milestone
      - milestone_3_amt   : uint64 — amount for Final Deployment
      - milestone_1_paid  : uint64 — 0 or 1
      - milestone_2_paid  : uint64 — 0 or 1
      - milestone_3_paid  : uint64 — 0 or 1
      - approver_address  : bytes  — authorised mentor/oracle address
    """

    # ── Global state keys ─────────────────────────────────────────────────────
    sponsor_key = Bytes("sponsor")
    student_key = Bytes("student")
    total_key = Bytes("total")
    approver_key = Bytes("approver")

    m1_amt_key = Bytes("m1_amt")
    m2_amt_key = Bytes("m2_amt")
    m3_amt_key = Bytes("m3_amt")
    m1_paid_key = Bytes("m1_paid")
    m2_paid_key = Bytes("m2_paid")
    m3_paid_key = Bytes("m3_paid")

    # ── Helper expressions ────────────────────────────────────────────────────

    is_approver = Txn.sender() == App.globalGet(approver_key)
    is_sponsor = Txn.sender() == App.globalGet(sponsor_key)

    # ── Application creation (deploy) ─────────────────────────────────────────
    on_create = Seq([
        # Validate: must provide sponsor, student, approver as accounts
        Assert(Txn.application_args.length() == Int(3)),

        App.globalPut(sponsor_key, Txn.application_args[0]),
        App.globalPut(student_key, Txn.application_args[1]),
        App.globalPut(approver_key, Txn.application_args[2]),
        App.globalPut(total_key, Int(0)),
        App.globalPut(m1_amt_key, Int(0)),
        App.globalPut(m2_amt_key, Int(0)),
        App.globalPut(m3_amt_key, Int(0)),
        App.globalPut(m1_paid_key, Int(0)),
        App.globalPut(m2_paid_key, Int(0)),
        App.globalPut(m3_paid_key, Int(0)),

        Approve(),
    ])

    # ── fund_escrow: Sponsor initialises milestone amounts ────────────────────
    on_fund = Seq([
        Assert(is_sponsor),
        Assert(Txn.application_args.length() == Int(4)),  # op, m1, m2, m3
        Assert(App.globalGet(total_key) == Int(0)),        # can only fund once

        App.globalPut(m1_amt_key, Btoi(Txn.application_args[1])),
        App.globalPut(m2_amt_key, Btoi(Txn.application_args[2])),
        App.globalPut(m3_amt_key, Btoi(Txn.application_args[3])),
        App.globalPut(
            total_key,
            Btoi(Txn.application_args[1]) + Btoi(Txn.application_args[2]) + Btoi(Txn.application_args[3]),
        ),

        Approve(),
    ])

    # ── release_milestone: Approver triggers fund release ─────────────────────
    # Args: ["release_milestone", "<milestone_index_1_2_3>"]
    milestone_index = Btoi(Txn.application_args[1])

    release_m1 = Seq([
        Assert(App.globalGet(m1_paid_key) == Int(0)),
        Assert(App.globalGet(m1_amt_key) > Int(0)),
        InnerTxnBuilder.Execute({
            TxnField.type_enum: TxnType.Payment,
            TxnField.receiver: App.globalGet(student_key),
            TxnField.amount: App.globalGet(m1_amt_key),
            TxnField.fee: Int(1000),
        }),
        App.globalPut(m1_paid_key, Int(1)),
        Approve(),
    ])

    release_m2 = Seq([
        Assert(App.globalGet(m1_paid_key) == Int(1)),   # m1 must be paid first
        Assert(App.globalGet(m2_paid_key) == Int(0)),
        Assert(App.globalGet(m2_amt_key) > Int(0)),
        InnerTxnBuilder.Execute({
            TxnField.type_enum: TxnType.Payment,
            TxnField.receiver: App.globalGet(student_key),
            TxnField.amount: App.globalGet(m2_amt_key),
            TxnField.fee: Int(1000),
        }),
        App.globalPut(m2_paid_key, Int(1)),
        Approve(),
    ])

    release_m3 = Seq([
        Assert(App.globalGet(m2_paid_key) == Int(1)),   # m2 must be paid first
        Assert(App.globalGet(m3_paid_key) == Int(0)),
        Assert(App.globalGet(m3_amt_key) > Int(0)),
        InnerTxnBuilder.Execute({
            TxnField.type_enum: TxnType.Payment,
            TxnField.receiver: App.globalGet(student_key),
            TxnField.amount: App.globalGet(m3_amt_key),
            TxnField.fee: Int(1000),
        }),
        App.globalPut(m3_paid_key, Int(1)),
        Approve(),
    ])

    on_release = Seq([
        Assert(is_approver),
        Cond(
            [milestone_index == Int(1), release_m1],
            [milestone_index == Int(2), release_m2],
            [milestone_index == Int(3), release_m3],
        ),
    ])

    # ── Emergency refund (only if no milestone paid yet) ──────────────────────
    on_refund = Seq([
        Assert(is_sponsor),
        Assert(App.globalGet(m1_paid_key) == Int(0)),
        Assert(App.globalGet(m2_paid_key) == Int(0)),
        Assert(App.globalGet(m3_paid_key) == Int(0)),
        InnerTxnBuilder.Execute({
            TxnField.type_enum: TxnType.Payment,
            TxnField.receiver: App.globalGet(sponsor_key),
            TxnField.amount: Balance(Global.current_application_address()) - Int(100_000),
            TxnField.fee: Int(1000),
        }),
        Approve(),
    ])

    # ── Route operations ──────────────────────────────────────────────────────
    operation = Txn.application_args[0]

    on_call = Cond(
        [operation == Bytes("fund_escrow"),       on_fund],
        [operation == Bytes("release_milestone"), on_release],
        [operation == Bytes("refund"),             on_refund],
    )

    # ── Main router ───────────────────────────────────────────────────────────
    program = Cond(
        [Txn.application_id() == Int(0), on_create],
        [Txn.on_completion() == OnComplete.DeleteApplication, Reject()],
        [Txn.on_completion() == OnComplete.UpdateApplication, Reject()],
        [Txn.on_completion() == OnComplete.OptIn, Approve()],
        [Txn.on_completion() == OnComplete.ClearState, Approve()],
        [Txn.on_completion() == OnComplete.NoOp, on_call],
    )

    return program


def clear_state_program():
    return Approve()


if __name__ == "__main__":
    import os

    approval = grant_escrow_contract()
    clear = clear_state_program()

    approval_teal = compileTeal(approval, mode=Mode.Application, version=8)
    clear_teal = compileTeal(clear, mode=Mode.Application, version=8)

    os.makedirs("compiled", exist_ok=True)

    with open("compiled/escrow_approval.teal", "w") as f:
        f.write(approval_teal)

    with open("compiled/escrow_clear.teal", "w") as f:
        f.write(clear_teal)

    print("✅ Smart contract compiled to compiled/escrow_approval.teal")
    print("✅ Clear state compiled to compiled/escrow_clear.teal")
