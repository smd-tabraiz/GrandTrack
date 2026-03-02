import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/glass_card.dart';
import '../widgets/tx_chip.dart';
import '../state/app_state.dart';

/// Unified transaction history — works in both Sponsor and Student contexts.
/// Pass [sponsorView] = true to show ALL student transactions.
class TransactionHistoryScreen extends StatefulWidget {
  final bool sponsorView;
  const TransactionHistoryScreen({super.key, this.sponsorView = false});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  String _filter = 'All'; // 'All' | 'release' | 'deposit'

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final allTx = widget.sponsorView
        ? appState.transactions
        : appState.studentTransactions;

    final filtered = _filter == 'All'
        ? allTx
        : allTx.where((t) => t.type == _filter).toList();

    final totalReleased = allTx
        .where((t) => t.type == 'release')
        .fold(0.0, (s, t) => s + t.amount);
    final totalDeposited = allTx
        .where((t) => t.type == 'deposit')
        .fold(0.0, (s, t) => s + t.amount);

    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        // ── Header ──
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.sponsorView ? 'All Transactions' : 'My Transactions',
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.sponsorView
                      ? 'All student milestone releases'
                      : 'Your on-chain fund movements',
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.download_rounded, color: AppTheme.primary, size: 16),
                  SizedBox(width: 6),
                  Text('Export',
                      style: TextStyle(
                          color: AppTheme.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ── Summary cards ──
        if (widget.sponsorView) ...[
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Total Released',
                  value: '${totalReleased.toStringAsFixed(0)} ALGO',
                  color: AppTheme.success,
                  icon: Icons.call_received_rounded,
                  subtitle: '${allTx.where((t) => t.type == 'release').length} transactions',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  label: 'Escrowed',
                  value: '${totalDeposited.toStringAsFixed(0)} ALGO',
                  color: AppTheme.primary,
                  icon: Icons.lock_rounded,
                  subtitle: '${allTx.where((t) => t.type == 'deposit').length} deposits',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

        // ── Blockchain notice ──
        GlassCard(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.verified_rounded,
                    color: AppTheme.secondary, size: 18),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Immutable Blockchain Records',
                        style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 2),
                    Text('All transactions are permanently stored on Algorand',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(),
        const SizedBox(height: 16),

        // ── Filters ──
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: ['All', 'release', 'deposit'].map((f) {
              final isSelected = _filter == f;
              final label = f == 'All'
                  ? 'All'
                  : f == 'release'
                      ? 'Releases'
                      : 'Deposits';
              return GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : AppTheme.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppTheme.cardBorder),
                  ),
                  child: Text(label,
                      style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500)),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // ── Transaction list ──
        ...filtered.asMap().entries
            .map((e) => _TxDetailCard(
                  tx: e.value,
                  index: e.key,
                  sponsorView: widget.sponsorView,
                )),

        if (filtered.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.textMuted.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.receipt_long_rounded,
                        color: AppTheme.textMuted, size: 40),
                  ),
                  const SizedBox(height: 14),
                  const Text('No transactions found',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 14)),
                  const SizedBox(height: 6),
                  const Text('Transactions appear here after milestones are approved',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: AppTheme.textMuted, fontSize: 12)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────── CARD ────────────────────────────────────────────

class _TxDetailCard extends StatefulWidget {
  final TransactionRecord tx;
  final int index;
  final bool sponsorView;
  const _TxDetailCard(
      {required this.tx, required this.index, this.sponsorView = false});

  @override
  State<_TxDetailCard> createState() => _TxDetailCardState();
}

class _TxDetailCardState extends State<_TxDetailCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tx = widget.tx;
    final isRelease = tx.type == 'release';
    final color = isRelease ? AppTheme.success : AppTheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlassCard(
        borderColor: isRelease
            ? AppTheme.success.withValues(alpha: 0.15)
            : AppTheme.primary.withValues(alpha: 0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row ──
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(tx.typeIcon, color: color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isRelease
                              ? '${tx.milestone} Release'
                              : 'Escrow Deposit',
                          style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        // Show student name prominently in sponsor view
                        if (widget.sponsorView && tx.studentName.isNotEmpty)
                          Text(
                            '${tx.studentName} · ${tx.category}',
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 11),
                          )
                        else
                          Text(
                            _formatTime(tx.timestamp),
                            style: const TextStyle(
                                color: AppTheme.textMuted, fontSize: 11),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${isRelease ? '+' : '−'}${tx.amount.toStringAsFixed(0)} ALGO',
                        style: TextStyle(
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                            color: AppTheme.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8)),
                        child: const Text('✓ Confirmed',
                            style: TextStyle(
                                color: AppTheme.success,
                                fontSize: 9,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppTheme.textMuted,
                    size: 18,
                  ),
                ],
              ),
            ),

            // ── Expanded details ──
            if (_expanded) ...[
              const SizedBox(height: 14),
              const Divider(color: AppTheme.cardBorder, height: 1),
              const SizedBox(height: 12),

              // Project info
              if (tx.projectTitle.isNotEmpty) ...[
                _DetailRow(Icons.folder_rounded, 'Project', tx.projectTitle,
                    AppTheme.primary),
                const SizedBox(height: 8),
              ],
              if (widget.sponsorView && tx.studentName.isNotEmpty) ...[
                _DetailRow(Icons.person_rounded, 'Student', tx.studentName,
                    AppTheme.secondary),
                const SizedBox(height: 8),
              ],
              if (tx.mentorName != null && tx.mentorName!.isNotEmpty) ...[
                _DetailRow(Icons.school_rounded, 'Approved by',
                    tx.mentorName!, AppTheme.accent),
                const SizedBox(height: 8),
              ],
              _DetailRow(Icons.category_rounded, 'Category', tx.category,
                  AppTheme.textSecondary),
              const SizedBox(height: 8),
              _DetailRow(Icons.access_time_rounded, 'Time',
                  _formatTime(tx.timestamp), AppTheme.textSecondary),
              const SizedBox(height: 12),

              // TX ID
              Row(
                children: [
                  const Text('TX ID:',
                      style: TextStyle(
                          color: AppTheme.textMuted, fontSize: 11)),
                  const SizedBox(width: 6),
                  TxChip(txId: tx.txId),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.open_in_new_rounded,
                            color: AppTheme.primary, size: 11),
                        SizedBox(width: 4),
                        Text('Algoexplorer',
                            style: TextStyle(
                                color: AppTheme.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _AddressRow('From', tx.from),
              const SizedBox(height: 4),
              _AddressRow('To  ', tx.to),
            ],
          ],
        ),
      ).animate(
          delay: Duration(milliseconds: 60 * widget.index.clamp(0, 8)))
          .fadeIn(duration: 400.ms)
          .slideY(begin: 0.08),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _DetailRow(this.icon, this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 13),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Text(label,
              style: const TextStyle(
                  color: AppTheme.textMuted, fontSize: 11)),
        ),
        Expanded(
          child: Text(value,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _AddressRow extends StatelessWidget {
  final String label;
  final String address;
  const _AddressRow(this.label, this.address);
  @override
  Widget build(BuildContext context) {
    final short = address.length > 22
        ? '${address.substring(0, 12)}…${address.substring(address.length - 6)}'
        : address;
    return Row(children: [
      SizedBox(
          width: 36,
          child: Text(label,
              style:
                  const TextStyle(color: AppTheme.textMuted, fontSize: 11))),
      const SizedBox(width: 6),
      Text(short,
          style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              fontFamily: 'monospace')),
    ]);
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final String subtitle;
  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon,
      required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: AppTheme.textMuted, fontSize: 10)),
                Text(value,
                    style: TextStyle(
                        color: color,
                        fontSize: 14,
                        fontWeight: FontWeight.w800),
                    overflow: TextOverflow.ellipsis),
                Text(subtitle,
                    style: TextStyle(
                        color: AppTheme.textMuted, fontSize: 9)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
