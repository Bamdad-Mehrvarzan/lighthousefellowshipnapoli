import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/l10n_extension.dart';
import '../responsive/app_breakpoints.dart';
import '../theme/app_colors.dart';

final class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onSelectTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = [
      (icon: Icons.home_outlined, active: Icons.home_rounded, label: l10n.navHome),
      (icon: Icons.calendar_today_outlined, active: Icons.calendar_today_rounded, label: l10n.navEvents),
      (icon: Icons.eco_outlined, active: Icons.eco_rounded, label: l10n.navGrow),
      (icon: Icons.edit_note_outlined, active: Icons.edit_note_rounded, label: l10n.navNotes),
      (icon: Icons.more_horiz_rounded, active: Icons.more_horiz_rounded, label: l10n.navMore),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = AppBreakpoints.ofWidth(constraints.maxWidth);

        if (sizeClass == ScreenSizeClass.compact) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelectTab,
              destinations: [
                for (final item in items)
                  NavigationDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.active),
                    label: item.label,
                  ),
              ],
            ),
          );
        }

        final isExtended = sizeClass == ScreenSizeClass.expanded;

        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                backgroundColor: AppColors.navy,
                extended: isExtended,
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _onSelectTab,
                indicatorColor: AppColors.gold.withValues(alpha: 0.2),
                selectedIconTheme: const IconThemeData(color: AppColors.gold),
                unselectedIconTheme:
                    const IconThemeData(color: AppColors.textOnDarkMuted),
                selectedLabelTextStyle: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelTextStyle: const TextStyle(
                  color: AppColors.textOnDarkMuted,
                  fontWeight: FontWeight.w500,
                ),
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: SvgPicture.asset(
                    'assets/icons/lighthouse_logo.svg',
                    width: 40,
                    height: 40,
                  ),
                ),
                destinations: [
                  for (final item in items)
                    NavigationRailDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.active),
                      label: Text(item.label),
                    ),
                ],
              ),
              Expanded(child: navigationShell),
            ],
          ),
        );
      },
    );
  }
}