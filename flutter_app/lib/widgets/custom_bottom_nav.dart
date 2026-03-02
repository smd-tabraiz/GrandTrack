import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final List<BottomNavItem> items;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.bg.withValues(alpha: 0.9),
        border: const Border(top: BorderSide(color: AppTheme.cardBorder, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(items.length, (index) {
          final isSelected = currentIndex == index;
          return GestureDetector(
            onTap: () => onTap(index),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary.withValues(alpha: 0.12) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    items[index].icon,
                    color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                    size: 22,
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 8),
                    Text(
                      items[index].label,
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class BottomNavItem {
  final IconData icon;
  final String label;
  BottomNavItem(this.icon, this.label);
}

final studentNavItems = [
  BottomNavItem(Icons.home_rounded, 'Home'),
  BottomNavItem(Icons.auto_awesome_rounded, 'Milestones'),
  BottomNavItem(Icons.account_balance_wallet_rounded, 'Wallet'),
  BottomNavItem(Icons.person_pin_rounded, 'Profile'),
];

final mentorNavItems = [
  BottomNavItem(Icons.dashboard_rounded, 'Dashboard'),
  BottomNavItem(Icons.rate_review_rounded, 'Reviews'),
  BottomNavItem(Icons.insights_rounded, 'Analytics'),
  BottomNavItem(Icons.person_pin_rounded, 'Profile'),
];

final sponsorNavItems = [
  BottomNavItem(Icons.account_balance_rounded, 'Grant Hub'),
  BottomNavItem(Icons.rocket_launch_rounded, 'Projects'),
  BottomNavItem(Icons.receipt_long_rounded, 'TX History'),
  BottomNavItem(Icons.person_pin_rounded, 'Profile'),
];
