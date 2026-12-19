import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma 02 ticket region: gold tournament banner + booking location row
/// with gold navigation arrow.
///
/// Source of truth: outer frame 350 wide, pad bottom 6, r20,
/// `#2BB673` @6% fill + `#2BB673` @20% hairline. Inner gold card r20,
/// pad 14, gap 4, `#F4B41A` @20% fill + hairline: `Tournament` /
/// date 12/500 `#A0A0A0`, venue 16/600 white, `Team:` 14/500 muted +
/// value 14/600 `#2BB673`. Location card r0, pad 14/10: label 12/500
/// muted, outline pin + location 14/500 white, 30x30 r10 nav box
/// (`#F4B41A` @8%) with the 16px gold navigation arrow.
///
/// Live bookings may carry only some of these fields: each block/row is
/// omitted when its value is null/empty, and the whole card shrinks when
/// nothing is known. The preview passes every value, unchanged.
class BookingDetailsTicketCard extends StatelessWidget {
  final String? tournament;
  final String? tournamentDate;
  final String? venue;
  final String? team;
  final String? location;

  const BookingDetailsTicketCard({
    super.key,
    this.tournament,
    this.tournamentDate,
    this.venue,
    this.team,
    this.location,
  });

  static bool _present(String? value) =>
      value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final hasGoldBlock = _present(venue) ||
        _present(team) ||
        _present(tournamentDate) ||
        _present(tournament);
    final hasLocation = _present(location);
    if (!hasGoldBlock && !hasLocation) return const SizedBox.shrink();

    return SportoGlassSurface(
      radius: layout.radius20,
      color: tokens.accentGreen.withValues(alpha: 0.06),
      borderColor: tokens.accentGreen.withValues(alpha: 0.2),
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasGoldBlock)
            SportoGlassSurface(
              radius: layout.radius20,
              color: tokens.gold.withValues(alpha: 0.2),
              borderColor: tokens.gold.withValues(alpha: 0.2),
              borderWidth: 0.5,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        _present(tournament) ? tournament! : 'Tournament',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.medium,
                          color: tokens.muted,
                          letterSpacing: 0,
                        ),
                      ),
                      const Spacer(),
                      if (_present(tournamentDate))
                        Text(
                          tournamentDate!,
                          style: SportoTextStyles.text(
                            size: SportoTextStyles.size12,
                            weight: SportoTextStyles.medium,
                            color: tokens.muted,
                            letterSpacing: 0,
                          ),
                        ),
                    ],
                  ),
                  if (_present(venue)) ...[
                    const SizedBox(height: 4),
                    Text(
                      venue!,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size16,
                        weight: SportoTextStyles.semiBold,
                        color: Colors.white,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                  if (_present(team)) ...[
                    const SizedBox(height: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Team: ',
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size14,
                              weight: SportoTextStyles.medium,
                              color: tokens.muted,
                              letterSpacing: 0,
                            ),
                          ),
                          TextSpan(
                            text: team,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size14,
                              weight: SportoTextStyles.semiBold,
                              color: tokens.accentGreen,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          if (hasGoldBlock && hasLocation) const SizedBox(height: 6),
          if (hasLocation)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Booking Location',
                          style: SportoTextStyles.text(
                            size: SportoTextStyles.size12,
                            weight: SportoTextStyles.medium,
                            color: tokens.muted,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const SportoSvgIcon(
                              SportoRefereeBookingIcons.locationPin,
                              width: 11,
                              height: 12,
                            ),
                            SizedBox(width: layout.space4),
                            Flexible(
                              child: Text(
                                location!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SportoTextStyles.text(
                                  size: SportoTextStyles.size14,
                                  weight: SportoTextStyles.medium,
                                  color: Colors.white,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => context.go('/book-referee/location'),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: tokens.gold.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: SportoSvgIcon(
                          SportoHomeRedesignIcons.navigation,
                          width: 16,
                          height: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
