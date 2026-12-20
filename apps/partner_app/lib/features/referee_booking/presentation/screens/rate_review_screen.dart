import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/booking_details_referee_header.dart';

/// Rate & Review (Figma 43/47 — exported under the completed-details name).
///
/// Referee identity comes from bloc state (selected referee, the confirmed
/// booking, or the latest completed booking); when none is known the header
/// shows only its label/pill and the prompt stays generic. Submit dispatches
/// [BookingRateReview] (stars + written review; quick tags stay UI-only
/// because the API does not store them) through the existing repository
/// path and only navigates once the bloc reports success. A failed call
/// keeps the screen open with an honest snackbar.
class RateReviewScreen extends StatefulWidget {
  const RateReviewScreen({super.key});

  @override
  State<RateReviewScreen> createState() => _RateReviewScreenState();
}

class _RateReviewScreenState extends State<RateReviewScreen> {
  final Set<String> _tags = {'On Time'};
  final TextEditingController _reviewController = TextEditingController();
  int _rating = 5;

  static const List<String> _allTags = [
    'Cancel Booking',
    'On Time',
    'Fair Decisions',
    'Good Communication',
    'Experienced',
  ];

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  ({String? name, String? sport, String bookingId}) _identity(
    BookingState state,
  ) {
    final completed = state.bookings
        .where((b) => b.status == BookingStatus.completed)
        .firstOrNull;
    final name = state.selectedReferee?.name ??
        state.bookingDetails?.refereeName ??
        completed?.refereeName;
    final sport = state.selectedReferee?.sport ?? state.bookingDetails?.sport;
    return (
      name: (name != null && name.trim().isNotEmpty) ? name : null,
      sport: (sport != null && sport.trim().isNotEmpty) ? sport : null,
      bookingId: state.bookingDetails?.id ?? completed?.id ?? '',
    );
  }

  Future<void> _submit(BookingState state) async {
    final identity = _identity(state);
    if (identity.bookingId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Open a completed booking to review it.'),
        ),
      );
      return;
    }
    final reviewText = _reviewController.text.trim();
    final bloc = context.read<BookingBloc>();
    final outcome = bloc.stream.firstWhere(
      (s) => s.ratings != null || s.hasError,
    );
    bloc.add(
      BookingRateReview(
        identity.bookingId,
        Rating(
          stars: _rating,
          // Tags are kept in the UI only: the API stores rating + comment.
          tags: _allTags.where(_tags.contains).toList(),
          review: reviewText.isEmpty ? null : reviewText,
        ),
      ),
    );
    final BookingState result;
    try {
      result = await outcome.timeout(const Duration(seconds: 15));
    } on TimeoutException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submission timed out. Please try again.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    if (result.hasError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error?.message ?? 'Unable to submit review.'),
        ),
      );
      return;
    }
    context.go('/bookings/upcoming');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    final state = context.watch<BookingBloc>().state;
    final identity = _identity(state);
    final refereeName = identity.name ?? '';

    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: 'Rate & Review',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
            children: [
              BookingDetailsRefereeHeader(
                referee: refereeName,
                sport: identity.sport,
                status: BookingDetailsStatus.completed,
              ),
              SizedBox(height: gap.space20),
              _RatingCard(
                prompt: identity.name == null
                    ? 'How was your referee?'
                    : 'How was ${identity.name}?',
                rating: _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),
              SizedBox(height: gap.space20),
              Text(
                'Quick Tags',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size14,
                  weight: SportoTextStyles.medium,
                  color: tokens.textTertiary,
                  letterSpacing: 0,
                ),
              ),
              SizedBox(height: gap.space10),
              Wrap(
                spacing: gap.space10,
                runSpacing: gap.space10,
                children: [
                  for (final tag in _allTags)
                    SportoTagChip(
                      label: tag,
                      selected: _tags.contains(tag),
                      onTap: () => setState(() {
                        if (!_tags.remove(tag)) _tags.add(tag);
                      }),
                    ),
                ],
              ),
              SizedBox(height: gap.space20),
              Text(
                'Written Review (optional)',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size14,
                  weight: SportoTextStyles.medium,
                  color: tokens.textTertiary,
                  letterSpacing: 0,
                ),
              ),
              SizedBox(height: gap.space10),
              _WrittenReviewField(controller: _reviewController),
              SizedBox(height: gap.space30),
              _SubmitButton(onTap: () => _submit(state)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingCard extends StatelessWidget {
  final String prompt;
  final int rating;
  final ValueChanged<int> onChanged;

  const _RatingCard({
    required this.prompt,
    required this.rating,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final goldFill = LinearGradient(
      colors: tokens.gradientGold.colors
          .map((c) => c.withValues(alpha: 0.06))
          .toList(),
    );
    final goldBorder = LinearGradient(
      colors: tokens.gradientGold.colors
          .map((c) => c.withValues(alpha: 0.5))
          .toList(),
    );
    return SportoGlassSurface(
      radius: layout.radius16,
      gradient: goldFill,
      borderGradient: goldBorder,
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            prompt,
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: Colors.white,
              letterSpacing: 0,
            ),
          ),
          SizedBox(height: layout.space10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 1; i <= 5; i++)
                Semantics(
                  button: true,
                  selected: i == rating,
                  label: 'Rate $i star${i == 1 ? '' : 's'}',
                  child: GestureDetector(
                    onTap: () => onChanged(i),
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: SportoSvgIcon(
                          SportoRefereeBookingIcons.starGold,
                          size: 30,
                          color: i <= rating ? null : tokens.textTertiary,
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

class _WrittenReviewField extends StatelessWidget {
  final TextEditingController controller;

  const _WrittenReviewField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final radius = BorderRadius.circular(layout.radius16);
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    );
    return Semantics(
      label: 'Written review, optional',
      textField: true,
      child: SizedBox(
        height: 100,
        child: TextField(
          controller: controller,
          expands: true,
          maxLines: null,
          minLines: null,
          keyboardType: TextInputType.multiline,
          textAlignVertical: TextAlignVertical.top,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            color: Colors.white,
            letterSpacing: 0,
          ),
          decoration: InputDecoration(
            hintText: 'Share more about your experience',
            hintStyle: SportoTextStyles.text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: tokens.textTertiary,
              letterSpacing: 0,
            ),
            filled: true,
            fillColor: tokens.cardElevated.withValues(alpha: 0.4),
            border: border,
            enabledBorder: border,
            focusedBorder: border,
            contentPadding: const EdgeInsets.all(14),
          ),
        ),
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final VoidCallback onTap;
  const _SubmitButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: 'Submit Review',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: SizedBox(
            width: 270,
            height: 48,
            child: SportoGlassSurface(
              radius: layout.radius16,
              gradient: tokens.gradientBlue,
              shadows: layout.buttonShadow(tokens.gradientBlue.colors.first),
              child: Center(
                child: Text(
                  'Submit Review',
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size16,
                    weight: SportoTextStyles.bold,
                    color: tokens.canvas,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
