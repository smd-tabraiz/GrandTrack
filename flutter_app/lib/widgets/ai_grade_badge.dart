import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AIGradeBadge extends StatelessWidget {
  final String grade;
  final double score;

  const AIGradeBadge({super.key, required this.grade, required this.score});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (grade) {
      case 'A': color = AppTheme.success; break;
      case 'B': color = AppTheme.primary; break;
      case 'C': color = AppTheme.warning; break;
      default: color = AppTheme.danger;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.psychology_rounded, color: color, size: 12),
          const SizedBox(width: 4),
          Text('AI Grade: $grade', style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w800)),
          const SizedBox(width: 6),
          Container(width: 1, height: 10, color: color.withValues(alpha: 0.3)),
          const SizedBox(width: 6),
          Text('${(score * 100).toInt()}%', style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
