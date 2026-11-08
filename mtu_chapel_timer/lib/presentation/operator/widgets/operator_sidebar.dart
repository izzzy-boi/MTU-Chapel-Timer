import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

enum OperatorNavTab {
  dashboard,
  programmes,
  settings;
}

/// Left-hand navigation sidebar for the Operator Dashboard.
class OperatorSidebar extends StatelessWidget {
  final OperatorNavTab currentTab;
  final ValueChanged<OperatorNavTab> onTabSelected;
  final bool isDisplayOpen;

  const OperatorSidebar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
    required this.isDisplayOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        border: Border(right: BorderSide(color: AppColors.darkBorder, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Branding Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.timer_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chapel Timer',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryDark,
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Desktop Pro',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.primaryLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.darkBorder),
          const SizedBox(height: 16),

          // Nav Items
          _buildNavItem(
            icon: Icons.dashboard_rounded,
            label: 'Dashboard',
            tab: OperatorNavTab.dashboard,
          ),
          _buildNavItem(
            icon: Icons.folder_rounded,
            label: 'Programmes',
            tab: OperatorNavTab.programmes,
          ),
          _buildNavItem(
            icon: Icons.tune_rounded,
            label: 'Display & Settings',
            tab: OperatorNavTab.settings,
          ),

          const Spacer(),

          // Public Screen Connection Status Card
          Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.darkBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.darkBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.tv_rounded,
                      size: 16,
                      color: isDisplayOpen ? AppColors.success : AppColors.textMutedDark,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isDisplayOpen ? 'Screen Linked' : 'Screen Offline',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDisplayOpen ? AppColors.success : AppColors.textMutedDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isDisplayOpen
                      ? 'Display window is active'
                      : 'Click Open Display to project',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMutedDark),
                ),
              ],
            ),
          ),

          // Offline indicator
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.cloud_off_rounded, size: 14, color: AppColors.textMutedDark),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '100% Offline Ready',
                    style: TextStyle(fontSize: 11, color: AppColors.textMutedDark),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required OperatorNavTab tab,
  }) {
    final isSelected = currentTab == tab;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => onTabSelected(tab),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.primaryLight : AppColors.textSecondaryDark,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? AppColors.textPrimaryDark : AppColors.textSecondaryDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
