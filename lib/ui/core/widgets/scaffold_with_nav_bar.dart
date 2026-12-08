import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';

/// Persistent navigation shell matching Figma bottom bar:
/// Home | Search | Center Green Camera/Scan FAB | Heart | Profile.
/// Adapts smoothly on wide screens (> 600px) with a centered mobile canvas or rail.
class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = navigationShell.currentIndex;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 650;

        final body = isWide
            ? ColoredBox(
                color: const Color(0xFFF7FBF6),
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 430),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: navigationShell,
                  ),
                ),
              )
            : navigationShell;

        return Scaffold(
          backgroundColor: isWide ? const Color(0xFFF7FBF6) : Colors.white,
          body: body,
          bottomNavigationBar: isWide
              ? Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: _FigmaBottomBar(
                      currentIndex: current,
                      onSelectBranch: _goBranch,
                      onScanPressed: () => context.push('/scan'),
                    ),
                  ),
                )
              : _FigmaBottomBar(
                  currentIndex: current,
                  onSelectBranch: _goBranch,
                  onScanPressed: () => context.push('/scan'),
                ),
        );
      },
    );
  }
}

class _FigmaBottomBar extends StatelessWidget {
  const _FigmaBottomBar({
    required this.currentIndex,
    required this.onSelectBranch,
    required this.onScanPressed,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectBranch;
  final VoidCallback onScanPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF142419).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
        border: const Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 74,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavIcon(
                selected: currentIndex == 0,
                boldAsset: 'assets/icons/icon_home_bold.svg',
                lightAsset: 'assets/icons/icon_home_light.svg',
                semanticLabel: 'Home',
                onTap: () => onSelectBranch(0),
              ),
              _NavIcon(
                selected: currentIndex == 1,
                boldAsset: 'assets/icons/icon_search_bold.svg',
                lightAsset: 'assets/icons/icon_search_light.svg',
                semanticLabel: 'Search',
                onTap: () => onSelectBranch(1),
              ),
              Semantics(
                button: true,
                label: 'Scan Food',
                child: InkWell(
                  onTap: onScanPressed,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.greenGlow,
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      currentIndex == 0
                          ? 'assets/icons/icon_scan_bold.svg'
                          : 'assets/icons/icon_camera_bold.svg',
                      width: 24,
                      height: 24,
                    ),
                  ),
                ),
              ),
              _NavIcon(
                selected: currentIndex == 2,
                boldAsset: 'assets/icons/icon_heart_bold.svg',
                lightAsset: 'assets/icons/icon_heart_light.svg',
                semanticLabel: 'Favorites',
                onTap: () => onSelectBranch(2),
              ),
              _NavIcon(
                selected: currentIndex == 3,
                boldAsset: 'assets/icons/icon_profile_bold.svg',
                lightAsset: 'assets/icons/icon_profile_light.svg',
                semanticLabel: 'Profile',
                onTap: () => onSelectBranch(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.selected,
    required this.boldAsset,
    required this.lightAsset,
    required this.semanticLabel,
    required this.onTap,
  });

  final bool selected;
  final String boldAsset;
  final String lightAsset;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: SvgPicture.asset(
              selected ? boldAsset : lightAsset,
              width: selected ? 34 : 30,
              height: selected ? 34 : 30,
              colorFilter: selected
                  ? const ColorFilter.mode(
                      AppColors.primaryGreen,
                      BlendMode.srcIn,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
