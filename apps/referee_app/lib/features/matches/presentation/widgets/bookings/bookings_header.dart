// Figma Home-Schedule header shared by the Bookings tabs (06/15/27/29/33).
//
// Regions:
//   - Greeting + "Bookings" title (49px)
//   - Search field (only on Requests tab, 64px: 10 + 44 + 10)
//   - Requests / Live / Upcoming / Completed tab row (36px visual bar with a
//     44px touch target; 8px of the hit area is transparent below the bar)
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_request_widgets.dart';
import 'bookings_common.dart';

String bookingsGreetingFor(DateTime now) {
  final hour = now.hour;
  if (hour < 12) return 'Good Morning';
  if (hour < 17) return 'Good Afternoon';
  return 'Good Evening';
}

class BookingsHeader extends StatelessWidget {
  final double scale;
  final String greeting;
  final bool showSearch;
  final int selectedIndex;
  final bool hasLive;
  final ValueChanged<int> onTabSelected;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final VoidCallback? onMicTap;

  const BookingsHeader({
    super.key,
    required this.scale,
    required this.greeting,
    required this.showSearch,
    required this.selectedIndex,
    required this.hasLive,
    required this.onTabSelected,
    this.searchController,
    this.onSearchChanged,
    this.onMicTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 49 * scale,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20 * scale,
              4 * scale,
              20 * scale,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 18 * scale,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: RefereeGradientText(
                      greeting,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFED7B00), Color(0xFFCF9E24)],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: bookingStyle(
                        scale: scale,
                        size: 14,
                        weight: FontWeight.w400,
                        lineHeight: 18,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 23 * scale,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Bookings',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: bookingStyle(
                        scale: scale,
                        size: 18,
                        weight: FontWeight.w700,
                        color: const Color(0xFFFFFFFF),
                        lineHeight: 23,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showSearch)
          SizedBox(
            height: math.max(44.0, 44 * scale) + 20 * scale,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16 * scale,
                vertical: 10 * scale,
              ),
              child: _BookingsSearchBar(
                scale: scale,
                controller: searchController,
                onChanged: onSearchChanged,
                onMicTap: onMicTap,
              ),
            ),
          ),
        _BookingsTabsBar(
          scale: scale,
          selectedIndex: selectedIndex,
          hasLive: hasLive,
          onTabSelected: onTabSelected,
        ),
      ],
    );
  }
}

class _BookingsSearchBar extends StatelessWidget {
  final double scale;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onMicTap;

  const _BookingsSearchBar({
    required this.scale,
    this.controller,
    this.onChanged,
    this.onMicTap,
  });

  @override
  Widget build(BuildContext context) {
    final barHeight = math.max(44.0, 44 * scale);
    return ClipRRect(
      key: const ValueKey('bookings_search_bar'),
      borderRadius: BorderRadius.circular(16 * scale),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: barHeight,
          padding: EdgeInsets.symmetric(horizontal: 12 * scale),
          decoration: BoxDecoration(
            color: const Color(0x1F767680),
            borderRadius: BorderRadius.circular(16 * scale),
            border: Border.all(color: const Color(0x14FFFFFF), width: 1),
          ),
          child: Row(
            children: [
              SportoSvgIcon(
                SportoHomeRedesignIcons.search,
                size: 22 * scale,
              ),
              SizedBox(width: 20 * scale),
              Expanded(
                child: TextField(
                  key: const ValueKey('bookings_search_field'),
                  controller: controller,
                  onChanged: onChanged,
                  maxLines: 1,
                  textInputAction: TextInputAction.search,
                  cursorColor: const Color(0xFFF4B41A),
                  style: TextStyle(
                    fontFamily: 'packages/ui_kit/Mulish',
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFFFFFFF),
                    height: 18 / 14,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    hintText: 'Search cricket, football..',
                    hintStyle: TextStyle(
                      fontFamily: 'packages/ui_kit/Mulish',
                      fontSize: 14 * scale,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFFA0A0A0),
                      height: 18 / 14,
                    ),
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 30 * scale,
                color: const Color(0x33A0A0A0),
              ),
              SizedBox(width: 15 * scale),
              Semantics(
                button: onMicTap != null,
                label: 'Voice search',
                child: GestureDetector(
                  key: const ValueKey('bookings_search_mic'),
                  onTap: onMicTap,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 44 * scale,
                    height: 44 * scale,
                    child: Center(
                      child: Opacity(
                        opacity: 0.5,
                        child: SportoSvgIcon(
                          SportoHomeRedesignIcons.mic,
                          size: 24 * scale,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingsTabsBar extends StatelessWidget {
  final double scale;
  final int selectedIndex;
  final bool hasLive;
  final ValueChanged<int> onTabSelected;

  const _BookingsTabsBar({
    required this.scale,
    required this.selectedIndex,
    required this.hasLive,
    required this.onTabSelected,
  });

  static const List<String> _labels = [
    'Requests',
    'Live',
    'Upcoming',
    'Completed',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: math.max(44.0, 44 * scale),
      child: Stack(
        children: [
          // 36px visual strip (Figma y=89..125 / y=153..189).
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 36 * scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x001B2335), Color(0x33394153)],
                  stops: [0.10, 1.0],
                ),
                border: const Border(
                  bottom: BorderSide(color: Color(0x14FFFFFF), width: 0.5),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20 * scale),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < _labels.length; i++) ...[
                    if (i > 0) SizedBox(width: 20 * scale),
                    _BookingsTab(
                      scale: scale,
                      index: i,
                      label: _labels[i],
                      selected: selectedIndex == i,
                      showLiveDot: i == 1 && hasLive,
                      onTap: () => onTabSelected(i),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingsTab extends StatelessWidget {
  final double scale;
  final int index;
  final String label;
  final bool selected;
  final bool showLiveDot;
  final VoidCallback onTap;

  const _BookingsTab({
    required this.scale,
    required this.index,
    required this.label,
    required this.selected,
    required this.showLiveDot,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: showLiveDot ? '$label tab, live available' : '$label tab',
      child: GestureDetector(
        key: ValueKey('bookings_tab_${label.toLowerCase()}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: math.max(44.0, 44 * scale),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              height: 36 * scale,
              child: Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 10 * scale),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showLiveDot) ...[
                          Container(
                            width: 8 * scale,
                            height: 8 * scale,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFFF3B3B),
                            ),
                          ),
                          SizedBox(width: 6 * scale),
                        ],
                        Text(
                          label,
                          maxLines: 1,
                          style: bookingStyle(
                            scale: scale,
                            size: 14,
                            weight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            color: selected
                                ? const Color(0xFFFFFFFF)
                                : const Color(0xFFA0A0A0),
                            lineHeight: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (selected)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        height: 2 * scale,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFED7B00), Color(0xFFCF9E24)],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
