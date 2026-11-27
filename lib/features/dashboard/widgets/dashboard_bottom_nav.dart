import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';

/// Responsive bottom navigation bar for Algabri ERP.
class DashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int index) onTap;

  const DashboardBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final surface = AppColors.surfaceOf(context);
    final border = AppColors.borderOf(context);

    return Container(
      decoration: BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: border, width: 1)),
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        height: 64,
        backgroundColor: surface,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard_rounded),
            label: AppStrings.navHome(context),
          ),
          NavigationDestination(
            icon: const Icon(Icons.domain_outlined),
            selectedIcon: const Icon(Icons.domain_rounded),
            label: AppStrings.t(context, 'المؤسسات', 'Companies'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_outlined),
            selectedIcon: const Icon(Icons.account_balance_rounded),
            label: AppStrings.navAccounts(context),
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart_rounded),
            label: AppStrings.navReports(context),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: AppStrings.navSettings(context),
          ),
        ],
      ),
    );
  }
}

/// Adaptive side navigation rail for tablet & desktop viewports.
class DashboardNavigationRail extends StatelessWidget {
  final int currentIndex;
  final Function(int index) onTap;
  final bool extended;

  const DashboardNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.extended = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        border: BorderDirectional(
          end: BorderSide(color: AppColors.borderOf(context), width: 1),
        ),
      ),
      child: NavigationRail(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        extended: extended,
        labelType: extended
            ? NavigationRailLabelType.none
            : NavigationRailLabelType.all,
        destinations: [
          NavigationRailDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard_rounded),
            label: Text(AppStrings.navHome(context)),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.domain_outlined),
            selectedIcon: const Icon(Icons.domain_rounded),
            label: Text(AppStrings.t(context, 'المؤسسات', 'Companies')),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.account_balance_outlined),
            selectedIcon: const Icon(Icons.account_balance_rounded),
            label: Text(AppStrings.navAccounts(context)),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart_rounded),
            label: Text(AppStrings.navReports(context)),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: Text(AppStrings.navSettings(context)),
          ),
        ],
      ),
    );
  }
}
