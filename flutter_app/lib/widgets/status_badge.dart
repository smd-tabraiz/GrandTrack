import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'active':
        color = AppTheme.primary;
        text = 'Active';
        icon = Icons.flash_on_rounded;
        break;
      case 'approved':
        color = AppTheme.success;
        text = 'Approved';
        icon = Icons.verified_rounded;
        break;
      case 'pending':
        color = AppTheme.warning;
        text = 'Pending';
        icon = Icons.hourglass_top_rounded;
        break;
      case 'open':
        color = AppTheme.secondary;
        text = 'Open Grant';
        icon = Icons.rocket_launch_rounded;
        break;
      case 'under_review':
        color = AppTheme.warning;
        text = 'Reviewing';
        icon = Icons.shield_rounded;
        break;
      case 'rejected':
        color = AppTheme.danger;
        text = 'Rejected';
        icon = Icons.cancel_rounded;
        break;
      default:
        color = AppTheme.textMuted;
        text = status;
        icon = Icons.info_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 8),
          Text(
            text.toUpperCase(),
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }
}
