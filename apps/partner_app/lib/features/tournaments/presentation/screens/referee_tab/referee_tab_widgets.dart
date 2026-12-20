import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_management_screen.dart' show RefereeScheduleMatch;
import 'referee_tab_data.dart';

/// Shared pieces of the standalone Referees tab
/// (`redesign/refree_standalone_tab`, 390 canvas).
///
/// Geometry comes from the Figma JSON: 20px gutters, 350-wide cards, 10px card
/// padding, 16/14/12 radii. Colours reuse the design tokens (`gold`,
/// `accentGreen`, `card`, `cardElevated`, `muted`, ...) instead of raw hexes
/// wherever a token exists.

const Color _ink = Color(0xFF090C10);
const Color _card = Color(0xFF1C2026);
const Color _hairline = Color(0x1AFFFFFF);

/// Blue accent gradient used by the segmented control and Ongoing pill.
const LinearGradient _blueGradient = LinearGradient(
  colors: [Color(0xFF7AD3FF), Color(0xFF4FBAF0)],
);

/// Orange accent gradient used by the Upcoming pill.
const LinearGradient _orangeGradient = LinearGradient(
  colors: [Color(0xFFFF9364), Color(0xFFF25F33)],
);

/// Gold hairline ring (`#FFC641` 0.06 -> 0.2 -> 0.06) used by the chips and
/// the Ready-to-Assign card.
const LinearGradient _goldRing = LinearGradient(
  colors: [Color(0x0FFFC641), Color(0x33FFC641), Color(0x0FFFC641)],
  stops: [0, 0.52, 1],
);

TextStyle _text({
  required double size,
  required FontWeight weight,
  Color? color,
}) =>
    SportoTextStyles.text(
        size: size, weight: weight, color: color, height: 1.2);

/// Header row: "Referees" (20 w700) + search pill that expands in place.
class RefereeTabHeader extends StatelessWidget {
  final bool searchOpen;
  final TextEditingController controller;
  final VoidCallback onOpenSearch;
  final VoidCallback onCloseSearch;
  final ValueChanged<String> onQueryChanged;

  const RefereeTabHeader({
    super.key,
    required this.searchOpen,
    required this.controller,
    required this.onOpenSearch,
    required this.onCloseSearch,
    required this.onQueryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final horizontal = context.sportoResponsive.horizontalPadding;
    return Container(
      color: const Color(0xFF0A0E12),
      padding: EdgeInsets.fromLTRB(horizontal, 4, horizontal, 10),
      child: Row(
        children: [
          if (!searchOpen) ...[
            Text(
              'Referees',
              style: _text(
                size: SportoTextStyles.size20,
                weight: SportoTextStyles.bold,
                color: Colors.white,
              ),
            ),
            const Spacer(),
          ],
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: searchOpen ? MediaQuery.sizeOf(context).width - 40 : 93,
            height: 44,
            child: searchOpen
                ? Center(
                    child: _OpenSearchField(
                      controller: controller,
                      onClose: onCloseSearch,
                      onChanged: onQueryChanged,
                    ),
                  )
                : _SearchPill(onTap: onOpenSearch),
          ),
        ],
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  final VoidCallback onTap;

  const _SearchPill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Search referees, matches and bookings',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: SportoGlassSurface(
            width: 93,
            height: 32,
            radius: 16,
            color: const Color(0xFF767680).withValues(alpha: 0.12),
            borderGradient: const LinearGradient(
              colors: [Color(0x66FFFFFF), Color(0x33FFFFFF), Color(0x66FFFFFF)],
              stops: [0, 0.48, 1],
            ),
            padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SportoSvgIcon(SportoRefereeBookingIcons.search, size: 20),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Search',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _text(
                      size: SportoTextStyles.size14,
                      weight: SportoTextStyles.regular,
                      color: const Color(0xFFA0A0A0),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OpenSearchField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onClose;
  final ValueChanged<String> onChanged;

  const _OpenSearchField({
    required this.controller,
    required this.onClose,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SportoGlassSurface(
      radius: 16,
      color: const Color(0xFF767680).withValues(alpha: 0.12),
      borderGradient: const LinearGradient(
        colors: [Color(0x66FFFFFF), Color(0x33FFFFFF), Color(0x66FFFFFF)],
        stops: [0, 0.48, 1],
      ),
      padding: const EdgeInsets.only(left: 12, right: 4),
      child: Row(
        children: [
          const SportoSvgIcon(SportoRefereeBookingIcons.search, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: TextField(
                controller: controller,
                autofocus: true,
                onChanged: onChanged,
                style: _text(
                  size: SportoTextStyles.size14,
                  weight: SportoTextStyles.regular,
                  color: Colors.white,
                ),
                cursorColor: context.sporto.gold,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'Search referees, matches, bookings',
                  hintStyle: _text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.regular,
                    color: const Color(0xFFA0A0A0),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Close search',
            onPressed: onClose,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            icon: const Icon(
              Icons.close_rounded,
              color: Color(0xFFA0A0A0),
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

/// Book Referee / Assign Referee segmented control (269x46, r60).
class RefereeSegmented extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const RefereeSegmented({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final muted = context.sporto.muted;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: _blueGradient.scale(0.10),
        borderRadius: BorderRadius.circular(60),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Segment(
            label: 'Book Referee',
            selected: selected == 0,
            muted: muted,
            onTap: () => onChanged(0),
          ),
          const SizedBox(width: 10),
          _Segment(
            label: 'Assign Referee',
            selected: selected == 1,
            muted: muted,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final String label;
  final bool selected;
  final Color muted;
  final VoidCallback onTap;

  const _Segment({
    required this.label,
    required this.selected,
    required this.muted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? null
                : const Color(0xFF0E0C08).withValues(alpha: 0.3),
            gradient: selected ? _blueGradient : null,
            borderRadius: BorderRadius.circular(60),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x3364C6F7),
                      blurRadius: 4,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: _text(
              size: SportoTextStyles.size14,
              weight:
                  selected ? SportoTextStyles.bold : SportoTextStyles.medium,
              color: selected ? const Color(0xFF0E0C08) : muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Yellow "Book A Referee" banner with the Book Now pill.
class BookRefereeBanner extends StatelessWidget {
  final VoidCallback onBookNow;

  const BookRefereeBanner({super.key, required this.onBookNow});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 45,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        decoration: BoxDecoration(
          color: context.sporto.gold,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Book A Referee',
                    style: _text(
                      size: SportoTextStyles.size14,
                      weight: SportoTextStyles.bold,
                      color: _ink,
                    ),
                  ),
                  Text(
                    'Request a referee for your tournament.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _text(
                      size: SportoTextStyles.size11,
                      weight: SportoTextStyles.semiBold,
                      color: _ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Semantics(
              button: true,
              label: 'Book Now',
              child: GestureDetector(
                onTap: onBookNow,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  height: 30,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _ink,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Book Now',
                    style: _text(
                      size: SportoTextStyles.size14,
                      weight: SportoTextStyles.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Green status pill used on booking rows: orange Upcoming / blue Ongoing.
class RefereeBookingStatusPill extends StatelessWidget {
  final bool ongoing;

  const RefereeBookingStatusPill({super.key, required this.ongoing});

  @override
  Widget build(BuildContext context) {
    final gradient = ongoing ? _blueGradient : _orangeGradient;
    final label = ongoing ? 'Ongoing' : 'Upcoming';
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 2, 5, 3),
      decoration: BoxDecoration(
        gradient: gradient.scale(0.06),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ongoing ? Icons.timer_outlined : Icons.schedule_rounded,
            size: 12,
            color: ongoing ? const Color(0xFF4FBAF0) : const Color(0xFFF25F33),
          ),
          const SizedBox(width: 2),
          SportoGradientText(
            label,
            gradient: gradient,
            style: _text(
              size: SportoTextStyles.size10,
              weight: SportoTextStyles.medium,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// 50x50 rounded referee photo (Figma `Frame 2`).
class RefereeAvatar extends StatelessWidget {
  final double size;

  const RefereeAvatar({super.key, this.size = 50});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.sporto.avatarGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(size * 0.263),
      ),
      clipBehavior: Clip.antiAlias,
      child: SportoAssetIcon(
        SportoRefereeBookingIcons.avatarRefereePhoto,
        size: size,
        fit: BoxFit.cover,
      ),
    );
  }
}

/// "Cricket · Kompally Turf Arena" line (sport green, venue muted).
///
/// One rich text line instead of a Row of Flexibles: the venue then gets all
/// the remaining width (a Row split the space evenly and ellipsised the venue
/// far too early) and only the real overflow is truncated.
class RefereeSportVenueLine extends StatelessWidget {
  final String? sport;
  final String? venue;

  const RefereeSportVenueLine({super.key, this.sport, this.venue});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final hasSport = sport != null && sport!.isNotEmpty;
    final hasVenue = venue != null && venue!.isNotEmpty;
    if (!hasSport && !hasVenue) return const SizedBox.shrink();
    final sportStyle = _text(
      size: SportoTextStyles.size10,
      weight: SportoTextStyles.semiBold,
      color: tokens.accentGreen,
    );
    final venueStyle = _text(
      size: SportoTextStyles.size10,
      weight: SportoTextStyles.medium,
      color: tokens.muted,
    );
    return Text.rich(
      TextSpan(
        children: [
          if (hasSport) TextSpan(text: sport, style: sportStyle),
          if (hasSport && hasVenue)
            TextSpan(
              text: '  •  ',
              style: _text(
                size: SportoTextStyles.size10,
                weight: SportoTextStyles.medium,
                color: tokens.textTertiary,
              ),
            ),
          if (hasVenue) TextSpan(text: venue, style: venueStyle),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// "Full Day · 13 Oct 2026 · 5:00 PM" meta line; empty segments are omitted.
class RefereeScheduleLine extends StatelessWidget {
  final String? duration;
  final String? date;
  final String? time;

  const RefereeScheduleLine({
    super.key,
    this.duration,
    this.date,
    this.time,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final segments = <Widget>[
      if (duration != null && duration!.isNotEmpty)
        Text(
          duration!,
          style: _text(
            size: SportoTextStyles.size10,
            weight: SportoTextStyles.medium,
            color: tokens.gold,
          ),
        ),
      if (date != null && date!.isNotEmpty)
        Text(
          date!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _text(
            size: SportoTextStyles.size10,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
          ),
        ),
      if (time != null && time!.isNotEmpty)
        Text(
          time!,
          style: _text(
            size: SportoTextStyles.size10,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
          ),
        ),
    ];
    if (segments.length == 1) return segments.first;
    final row = <Widget>[];
    for (var i = 0; i < segments.length; i++) {
      if (i > 0) row.add(const _MiniDot());
      row.add(Flexible(child: segments[i]));
    }
    return Row(children: row);
  }
}

class _MiniDot extends StatelessWidget {
  const _MiniDot();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: SportoSvgIcon(
          SportoRefereeBookingIcons.dotSeparatorSmall,
          size: 2,
        ),
      );
}

/// "Ready to Assign (n)" card (gold 6% surface, gold hairline, r16).
class ReadyToAssignSection extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final List<ReadyToAssignBooking> bookings;
  final VoidCallback onRetry;
  final ValueChanged<ReadyToAssignBooking> onOpen;

  const ReadyToAssignSection({
    super.key,
    required this.isLoading,
    required this.error,
    required this.bookings,
    required this.onRetry,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return SportoGlassSurface(
      radius: 16,
      color: tokens.gold.withValues(alpha: 0.06),
      borderGradient: _goldRing,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Ready to Assign (${bookings.length})',
            style: _text(
              size: SportoTextStyles.size14,
              weight: SportoTextStyles.semiBold,
              color: tokens.accentGreen,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Confirmed referee bookings awaiting match assignments.',
            style: _text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
            ),
          ),
          const SizedBox(height: 10),
          if (isLoading) ...[
            const _ReadyCardSkeleton(),
            const SizedBox(height: 10),
            const _ReadyCardSkeleton(),
          ] else if (error != null)
            _SectionError(message: error!, onRetry: onRetry)
          else if (bookings.isEmpty)
            _SectionEmpty(
              icon: Icons.event_available_rounded,
              message: 'No referee bookings waiting for a match.',
            )
          else
            for (var i = 0; i < bookings.length; i++) ...[
              ReadyBookingCard(
                booking: bookings[i],
                onTap: () => onOpen(bookings[i]),
              ),
              if (i != bookings.length - 1) const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

/// One 70-high booking row inside Ready to Assign.
class ReadyBookingCard extends StatelessWidget {
  final ReadyToAssignBooking booking;
  final VoidCallback onTap;

  const ReadyBookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${booking.refereeName}, ${booking.statusLabel} booking',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          radius: 16,
          color: context.sporto.card,
          borderGradient: SportoGlassBorders.green,
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RefereeAvatar(),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                booking.refereeName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _text(
                                  size: SportoTextStyles.size14,
                                  weight: SportoTextStyles.semiBold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              RefereeSportVenueLine(
                                sport: booking.sportName,
                                venue: booking.venueName,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        RefereeBookingStatusPill(ongoing: booking.isOngoing),
                      ],
                    ),
                    const SizedBox(height: 2),
                    RefereeScheduleLine(
                      duration: booking.durationLabel,
                      date: booking.dateLabel,
                      time: booking.timeLabel,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// By Date / By Venue chips; tapping the active chip clears the sort.
class RefereeFilterRow extends StatelessWidget {
  final RefereeTabSort sort;
  final ValueChanged<RefereeTabSort> onChanged;

  const RefereeFilterRow({
    super.key,
    required this.sort,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Figma row is 350 wide with 20 horizontal padding -> two 149 chips.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _FilterChip(
              label: 'By Date',
              icon: Icons.calendar_today_rounded,
              active: sort == RefereeTabSort.date,
              onTap: () => onChanged(
                sort == RefereeTabSort.date
                    ? RefereeTabSort.none
                    : RefereeTabSort.date,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _FilterChip(
              label: 'By Venue',
              icon: Icons.location_on_outlined,
              active: sort == RefereeTabSort.venue,
              onTap: () => onChanged(
                sort == RefereeTabSort.venue
                    ? RefereeTabSort.none
                    : RefereeTabSort.venue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final foreground = active ? tokens.gold : Colors.white;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          radius: 12,
          color: active ? tokens.gold.withValues(alpha: 0.10) : _card,
          borderGradient: _goldRing,
          padding: const EdgeInsets.all(10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: _text(
                  size: SportoTextStyles.size12,
                  weight: SportoTextStyles.medium,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Needs Referee" header + the match cards (or its loading/empty/error).
class NeedsRefereeSection extends StatelessWidget {
  final bool isLoading;
  final String? error;
  final List<RefereeScheduleMatch> matches;
  final bool expanded;
  final VoidCallback onRetry;
  final VoidCallback onToggleExpand;
  final ValueChanged<RefereeScheduleMatch> onAssign;

  /// Injectable clock for the Today/Tomorrow match labels.
  final DateTime? now;

  /// Matches shown while collapsed (Figma shows three).
  static const int collapsedCount = 3;

  const NeedsRefereeSection({
    super.key,
    required this.isLoading,
    required this.error,
    required this.matches,
    required this.expanded,
    required this.onRetry,
    required this.onToggleExpand,
    required this.onAssign,
    this.now,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final visible = expanded ? matches : matches.take(collapsedCount).toList();
    final canExpand = matches.length > collapsedCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 26,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Needs Referee',
                  style: _text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.medium,
                    color: tokens.muted,
                  ),
                ),
              ),
              if (canExpand || expanded)
                Semantics(
                  button: true,
                  label: expanded ? 'Show less matches' : 'View all matches',
                  child: GestureDetector(
                    onTap: onToggleExpand,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SportoGradientText(
                          expanded ? 'Show less' : 'View all',
                          gradient: _blueGradient,
                          style: _text(
                            size: SportoTextStyles.size12,
                            weight: SportoTextStyles.regular,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_right_rounded,
                          size: 14,
                          color: const Color(0xFF4FBAF0),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (isLoading) ...[
          const _MatchCardSkeleton(),
          const SizedBox(height: 10),
          const _MatchCardSkeleton(),
        ] else if (error != null)
          _SectionError(message: error!, onRetry: onRetry)
        else if (matches.isEmpty)
          const _SectionEmpty(
            icon: Icons.verified_rounded,
            message: 'Every match has a referee assigned.',
          )
        else
          for (var i = 0; i < visible.length; i++) ...[
            RefereeMatchCard(
              match: visible[i],
              now: now,
              onAssign: () => onAssign(visible[i]),
            ),
            if (i != visible.length - 1) const SizedBox(height: 10),
          ],
      ],
    );
  }
}

/// One 107-high match card: round + time, teams, tournament + Assign button.
class RefereeMatchCard extends StatelessWidget {
  final RefereeScheduleMatch match;
  final VoidCallback onAssign;

  /// Injectable clock so the Today/Tomorrow label is testable.
  final DateTime? now;

  const RefereeMatchCard({
    super.key,
    required this.match,
    required this.onAssign,
    this.now,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final timeLabel = formatMatchTimeLabel(
      date: match.rawMatch?.matchDate ?? match.date,
      time: match.rawMatch?.startTime,
      now: now,
    );
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  match.round,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.medium,
                    color: tokens.accentGreen,
                  ),
                ),
              ),
              if (timeLabel != null) ...[
                const SizedBox(width: 8),
                Text(
                  timeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.medium,
                    color: tokens.muted,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          const _Hairline(),
          const SizedBox(height: 4),
          MatchTeamsRow(teamA: match.teamA, teamB: match.teamB),
          const SizedBox(height: 4),
          const _Hairline(),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  match.tournamentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.semiBold,
                    color: tokens.textTertiary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                button: true,
                label:
                    'Assign Referee for ${match.teamA} versus ${match.teamB}',
                child: GestureDetector(
                  onTap: onAssign,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tokens.gold,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A4F0E00),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      'Assign Referee',
                      style: _text(
                        size: SportoTextStyles.size14,
                        weight: SportoTextStyles.bold,
                        color: _ink,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Team A / Vs / Team B row.
class MatchTeamsRow extends StatelessWidget {
  final String teamA;
  final String teamB;

  const MatchTeamsRow({super.key, required this.teamA, required this.teamB});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            teamA,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _text(
              size: SportoTextStyles.size14,
              weight: SportoTextStyles.medium,
              color: Colors.white,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            'Vs',
            style: _text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: const Color(0xFFAAAAAA),
            ),
          ),
        ),
        Expanded(
          child: Text(
            teamB,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _text(
              size: SportoTextStyles.size14,
              weight: SportoTextStyles.medium,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) =>
      Container(height: 0.5, color: _hairline);
}

class _SectionError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _SectionError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF17191E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x59FE464B)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: tokens.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.regular,
                color: tokens.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onRetry,
            behavior: HitTestBehavior.opaque,
            child: Text(
              'Retry',
              style: _text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.bold,
                color: tokens.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionEmpty extends StatelessWidget {
  final IconData icon;
  final String message;

  const _SectionEmpty({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF17191E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: tokens.textTertiary, size: 22),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: _text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadyCardSkeleton extends StatelessWidget {
  const _ReadyCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.sporto.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          SportoShimmer(width: 50, height: 50, borderRadius: 13),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SportoShimmer(width: 130, height: 14, borderRadius: 4),
                SizedBox(height: 6),
                SportoShimmer(width: 170, height: 10, borderRadius: 4),
                SizedBox(height: 8),
                SportoShimmer(width: 200, height: 10, borderRadius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchCardSkeleton extends StatelessWidget {
  const _MatchCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2026),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SportoShimmer(width: 90, height: 12, borderRadius: 4),
              Spacer(),
              SportoShimmer(width: 90, height: 12, borderRadius: 4),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              SportoShimmer(width: 110, height: 14, borderRadius: 4),
              Spacer(),
              SportoShimmer(width: 110, height: 14, borderRadius: 4),
            ],
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SportoShimmer(height: 12, borderRadius: 4),
              ),
              SizedBox(width: 10),
              SportoShimmer(width: 121, height: 30, borderRadius: 12),
            ],
          ),
        ],
      ),
    );
  }
}

/// 0.5-opacity vertical hairline used by the date strip.
class VerticalHairline extends StatelessWidget {
  final double height;

  const VerticalHairline({super.key, this.height = 29});

  @override
  Widget build(BuildContext context) => Container(
        width: 0.5,
        height: height,
        color: const Color(0x33FFFFFF),
      );
}
