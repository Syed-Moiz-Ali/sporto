import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'bookings_screen.dart';
import 'home_dashboard_screen.dart';
import 'profile_screen.dart';
import 'referee_scoring_tab_screen.dart';
import 'schedule_matches_screen.dart';

/// Authenticated referee shell with the full Figma 5-tab Navbar:
/// Home / Bookings / Scoring / Matches / Profile.
///
/// Specs from `redesign/full_refree_figma/screens/01_Home/Home.json`
/// (Navbar frame):
/// - Height: 54px (+ bottom safe area)
/// - Top corners: 14px
/// - Background: #2C2C2A at 50%
/// - Backdrop blur: 80px
/// - 5 equal tabs, 4px side padding
/// - Active label: 12px w600 #F4B41A + 6px dot at y=51
/// - Inactive label: 12px w500 #A0A0A0
class RefereeShellScreen extends StatefulWidget {
  final int initialIndex;

  /// Disable polling in widget tests.
  final bool enableRequestPolling;

  const RefereeShellScreen({
    super.key,
    this.initialIndex = 0,
    this.enableRequestPolling = true,
  });

  @override
  State<RefereeShellScreen> createState() => RefereeShellScreenState();
}

class RefereeShellScreenState extends State<RefereeShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 4);
  }

  void setIndex(int index) {
    final clamped = index.clamp(0, 4);
    if (_currentIndex != clamped) {
      setState(() => _currentIndex = clamped);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final pollInterval = widget.enableRequestPolling
        ? const Duration(seconds: 20)
        : Duration.zero;

    return Scaffold(
      backgroundColor: const Color(0xFF090C10),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                RefereeHomeDashboardScreen(
                  pollInterval: pollInterval,
                  onBookingsTap: () => setIndex(1),
                ),
                RefereeBookingsScreen(pollInterval: pollInterval),
                const RefereeScoringTabScreen(),
                const ScheduleMatchesScreen(),
                const RefereeProfileScreen(),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _FigmaRefereeNavBar(
              currentIndex: _currentIndex,
              onTap: setIndex,
              scale: scale,
              bottomInset: bottomInset,
            ),
          ),
        ],
      ),
    );
  }
}

class _FigmaRefereeNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final double scale;
  final double bottomInset;

  const _FigmaRefereeNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.scale,
    required this.bottomInset,
  });

  static const _items = [
    _NavBarItemData(
      label: 'Home',
      activeAsset: SportoHomeRedesignIcons.navHomeActive,
      inactiveAsset: SportoHomeRedesignIcons.navHomeInactive,
    ),
    _NavBarItemData(
      label: 'Bookings',
      activeAsset: SportoHomeRedesignIcons.navBookingsActive,
      inactiveAsset: SportoHomeRedesignIcons.navBookingsInactive,
    ),
    _NavBarItemData(
      label: 'Scoring',
      activeAsset: SportoHomeRedesignIcons.navScoringActive,
      inactiveAsset: SportoHomeRedesignIcons.navScoringInactive,
    ),
    _NavBarItemData(
      label: 'Matches',
      activeAsset: SportoHomeRedesignIcons.navMatchesActive,
      inactiveAsset: SportoHomeRedesignIcons.navMatchesInactive,
    ),
    _NavBarItemData(
      label: 'Profile',
      activeAsset: SportoHomeRedesignIcons.navProfileActive,
      inactiveAsset: SportoHomeRedesignIcons.navProfileInactive,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final navHeight = 54 * scale;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(14 * scale),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: navHeight + bottomInset,
          padding: EdgeInsets.only(bottom: bottomInset),
          decoration: BoxDecoration(
            color: const Color(0x802C2C2A),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(14 * scale),
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 3,
                offset: Offset(0, 0),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4 * scale),
            child: Row(
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final isActive = index == currentIndex;

                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: isActive,
                    label: item.label,
                    child: GestureDetector(
                      key: ValueKey('referee_nav_tab_${item.label}'),
                      onTap: () => onTap(index),
                      behavior: HitTestBehavior.opaque,
                      child: SizedBox(
                        height: navHeight,
                        child: Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            Positioned(
                              top: 4.5 * scale,
                              child: SportoSvgIcon(
                                isActive
                                    ? item.activeAsset
                                    : item.inactiveAsset,
                                width: 30 * scale,
                                height: 30 * scale,
                              ),
                            ),
                            Positioned(
                              top: 34.5 * scale,
                              left: 0,
                              right: 0,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12 * scale,
                                  fontWeight: isActive
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isActive
                                      ? const Color(0xFFF4B41A)
                                      : const Color(0xFFA0A0A0),
                                  height: 1.0,
                                  fontFamily: 'packages/ui_kit/Quicksand',
                                ),
                              ),
                            ),
                            if (isActive)
                              Positioned(
                                top: 51 * scale,
                                child: Container(
                                  width: 6 * scale,
                                  height: 6 * scale,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color(0xFFF4B41A),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarItemData {
  final String label;
  final String activeAsset;
  final String inactiveAsset;

  const _NavBarItemData({
    required this.label,
    required this.activeAsset,
    required this.inactiveAsset,
  });
}
