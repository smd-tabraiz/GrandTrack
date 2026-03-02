"""
GrantTrack Smart Contract Deployment Script
============================================
Uses the Algorand Python SDK (py-algorand-sdk) to:
  1. Compile the PyTeal contract
  2. Deploy to Algorand TestNet
  3. Fund the escrow
  4. Trigger milestone releases
"""

import os
import base64
from algosdk import account, mnemonic
from algosdk.v2client import algod
from algosdk.transaction import (
    ApplicationCreateTxn, ApplicationNoOpTxn,
    StateSchema, OnComplete, wait_for_confirmation,
    PaymentTxn, assign_group_id
)

# ─── Configuration ────────────────────────────────────────────────────────────

ALGOD_ADDRESS = "https://testnet-api.algonode.cloud"
ALGOD_TOKEN = ""  # AlgoNode doesn't need a token

# Load keys from environment (NEVER hardcode in production)
SPONSOR_MNEMONIC = os.getenv("SPONSOR_MNEMONIC", "")
SPONSOR_ADDRESS = account.address_from_private_key(
    mnemonic.to_private_key(SPONSOR_MNEMONIC)
) if SPONSOR_MNEMONIC else "SPONSOR_ADDRESS_PLACEHOLDER"

STUDENT_ADDRESS = os.getenv("STUDENT_ADDRESS", "STUDENT_ADDRESS_PLACEHOLDER")
APPROVER_ADDRESS = os.getenv("APPROVER_ADDRESS", "APPROVER_ADDRESS_PLACEHOLDER")

# Milestone amounts in microALGO (1 ALGO = 1,000,000 microALGO)
TOTAL_ALGO = 5000
MILESTONE_1_ALGO = 1667
MILESTONE_2_ALGO = 1667
MILESTONE_3_ALGO = 1666

def to_micro(algo: int) -> int:
    return algo * 1_000_000

# ─── Algod client ────────────────────────────────────────────────────────────

def get_client():
    return algod.AlgodClient(ALGOD_TOKEN, ALGOD_ADDRESS)

# ─── Deploy Contract ─────────────────────────────────────────────────────────

def deploy_escrow():
    """
    Compile + deploy the escrow smart contract to Algorand TestNet.
    Returns the application ID.
    """
    client = get_client()

    # Load compiled TEAL
    with open("compiled/escrow_approval.teal", "r") as f:
        approval_teal = f.read()
    with open("compiled/escrow_clear.teal", "r") as f:
        clear_teal = f.read()

    # Compile TEAL
    approval_result = client.compile(approval_teal)
    clear_result = client.compile(clear_teal)
    approval_program = base64.b64decode(approval_result["result"])
    clear_program = base64.b64decode(clear_result["result"])

    # State schema: 10 global keys, 0 local
    global_schema = StateSchema(num_uints=7, num_byte_slices=3)
    local_schema = StateSchema(num_uints=0, num_byte_slices=0)

    sp = client.suggested_params()
    private_key = mnemonic.to_private_key(SPONSOR_MNEMONIC)

    # Creation args: sponsor, student, approver addresses
    app_args = [
        SPONSOR_ADDRESS.encode(),
        STUDENT_ADDRESS.encode(),
        APPROVER_ADDRESS.encode(),
    ]

    txn = ApplicationCreateTxn(
        sender=SPONSOR_ADDRESS,
        sp=sp,
        on_complete=OnComplete.NoOpOC,
        approval_program=approval_program,
        clear_program=clear_program,
        global_schema=global_schema,
        local_schema=local_schema,
        app_args=app_args,
    )

    signed = txn.sign(private_key)
    tx_id = client.send_transaction(signed)
    result = wait_for_confirmation(client, tx_id, 4)
    app_id = result["application-index"]

    print(f"✅ Escrow Contract Deployed!")
    print(f"   App ID: {app_id}")
    print(f"   TX ID:  {tx_id}")
    print(f"   View:   https://testnet.algoexplorer.io/application/{app_id}")
    return app_id

# ─── Fund Escrow ─────────────────────────────────────────────────────────────

def fund_escrow(app_id: int):
    """
    Atomically:
      1. Send ALGO to the contract's escrow address (payment)
      2. Call fund_escrow() to set milestone amounts
    """
    client = get_client()
    private_key = mnemonic.to_private_key(SPONSOR_MNEMONIC)
    sp = client.suggested_params()

    escrow_address = get_application_address(app_id)

    # Payment to escrow
    pay_txn = PaymentTxn(
        sender=SPONSOR_ADDRESS,
        sp=sp,
        receiver=escrow_address,
        amt=to_micro(TOTAL_ALGO),
    )

    # App call: fund_escrow
    app_args = [
        b"fund_escrow",
        to_micro(MILESTONE_1_ALGO).to_bytes(8, "big"),
        to_micro(MILESTONE_2_ALGO).to_bytes(8, "big"),
        to_micro(MILESTONE_3_ALGO).to_bytes(8, "big"),
    ]
    call_txn = ApplicationNoOpTxn(
        sender=SPONSOR_ADDRESS,
        sp=sp,
        index=app_id,
        app_args=app_args,
    )

    # Group both transactions atomically
    assign_group_id([pay_txn, call_txn])
    signed_pay = pay_txn.sign(private_key)
    signed_call = call_txn.sign(private_key)

    tx_id = client.send_transactions([signed_pay, signed_call])
    wait_for_confirmation(client, tx_id, 4)

    print(f"✅ Escrow funded with {TOTAL_ALGO} ALGO")
    print(f"   TX ID: {tx_id}")
    return tx_id

# ─── Release Milestone ────────────────────────────────────────────────────────

def release_milestone(app_id: int, milestone_index: int, approver_mnemonic: str):
    """
    Called after AI + Mentor approval.
    Sends milestone funds from escrow to student wallet on-chain.
    """
    client = get_client()
    private_key = mnemonic.to_private_key(approver_mnemonic)
    approver_address = account.address_from_private_key(private_key)
    sp = client.suggested_params()

    app_args = [
        b"release_milestone",
        milestone_index.to_bytes(8, "big"),
    ]

    txn = ApplicationNoOpTxn(
        sender=approver_address,
        sp=sp,
        index=app_id,
        app_args=app_args,
        accounts=[STUDENT_ADDRESS],
    )

    signed = txn.sign(private_key)
    tx_id = client.send_transaction(signed)
    wait_for_confirmation(client, tx_id, 4)

    amounts = [MILESTONE_1_ALGO, MILESTONE_2_ALGO, MILESTONE_3_ALGO]
    print(f"✅ Milestone {milestone_index} released: {amounts[milestone_index - 1]} ALGO → {STUDENT_ADDRESS}")
    print(f"   TX ID: {tx_id}")
    print(f"   View:  https://testnet.algoexplorer.io/tx/{tx_id}")
    return tx_id

def get_application_address(app_id: int) -> str:
    """Derive the escrow address from the app ID."""
    import hashlib
    data = b"appID" + app_id.to_bytes(8, "big")
    h = hashlib.new("sha512_256")
    h.update(data)
    return base64.b32encode(h.digest()).decode().rstrip("=")

# ─── CLI Demo ─────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    print("🚀 GrantTrack Algorand Deployment")
    print("=" * 40)
    if not SPONSOR_MNEMONIC:
        print("⚠️  Set SPONSOR_MNEMONIC env var to deploy.")
        print("   Example flow:")
        print("   1. python escrow.py compile  → generates TEAL")
        print("   2. python escrow.py deploy   → deploys to TestNet")
        print("   3. python escrow.py fund     → locks ALGO in escrow")
        print("   4. python escrow.py release 1 → releases Milestone 1")
    else:
        import sys
        cmd = sys.argv[1] if len(sys.argv) > 1 else "help"
        if cmd == "deploy":
            app_id = deploy_escrow()
            print(f"\nSave your App ID: {app_id}")
        elif cmd == "fund":
            app_id = int(sys.argv[2])
            fund_escrow(app_id)
        elif cmd == "release":
            app_id = int(sys.argv[2])
            m_idx = int(sys.argv[3])
            approver_mn = os.getenv("APPROVER_MNEMONIC", "")
            release_milestone(app_id, m_idx, approver_mn)
