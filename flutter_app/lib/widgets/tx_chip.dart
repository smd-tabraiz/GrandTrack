import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TxChip extends StatelessWidget {
  final String txId;
  const TxChip({super.key, required this.txId});

  @override
  Widget build(BuildContext context) {
    final short = txId.length > 20 ? '${txId.substring(0, 10)}...${txId.substring(txId.length - 8)}' : txId;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.cardBorder.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.cardBorder.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.link_rounded, color: AppTheme.textMuted, size: 12),
          const SizedBox(width: 4),
          Text(short, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
