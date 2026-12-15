import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/booking_venue_card.dart';
import '../widgets/extension_payment_summary.dart';
import '../widgets/payment_flow/pf_amounts.dart';
import '../widgets/payment_flow/pf_breakdown_card.dart';
import '../widgets/payment_flow/pf_gradient_cta.dart';
import '../widgets/payment_flow/pf_payment_methods.dart';
import '../widgets/payment_flow/pf_referee_header.dart';

/// Payment — Figma 12 (quick) / 25 (direct) / 51 (extension).
///
/// Two modes in ONE screen (route-driven):
/// * normal — existing quick/choose pay flow → `/book-referee/success`.
///   Total comes from [pfAmountsFromState] (created-booking total, else
///   selected-referee fee + 10%); `—` when neither exists yet.
/// * extension — "Pay For Extension" (Figma 51): extension breakdown
///   + the same payment-method block → extension success.
///
/// Extension has NO backend yet: [isExtensionMock] is an explicit mock flag.
/// TODO(extension-backend): replace [kMockExtension] with the real
/// `POST /partner/bookings/:id/extension/quote` response before launch.
///
/// Payment wiring is unchanged: Wallet method calls
/// `repository.payBooking(id, Payment(id: 'wallet'))` which the API
/// repository routes to `payPartnerBookingWallet` (the only live payment
/// route; mock initiate/verify return 404 server-side); Credit Card uses
/// the external initiate+verify path inside the repository. Failures
/// (e.g. insufficient wallet balance, 422) surface as an honest snackbar
/// and never navigate to success.
class PaymentScreen extends StatefulWidget {
  /// When true, render the Figma 51 extension variant with mock numbers.
  final bool isExtensionMock;

  const PaymentScreen({super.key, this.isExtensionMock = false});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

/// Mock extension quote — Figma 51 exact values, NOT real booking amounts.
const kMockExtension = (
  extensionTime: '7:00 PM \u2192 10:00 PM',
  refereeFee: '\u20B91200',
  platformFee: '\u20B9120',
  total: '\u20B91320',
);

class _PaymentScreenState extends State<PaymentScreen> {
  int _method = 1; // 0 = Credit Card, 1 = Wallet (G Pay default per Figma)
  bool _paying = false;

  Future<void> _pay() async {
    if (widget.isExtensionMock) {
      setState(() => _paying = true);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      context.go('/book-referee/extension-success');
      return;
    }
    final bloc = context.read<BookingBloc>();
    final bookingId = bloc.state.bookingDetails?.id ??
        (bloc.state.bookings.isNotEmpty ? bloc.state.bookings.first.id : null);
    if (bookingId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create the booking first.')),
      );
      return;
    }
    setState(() => _paying = true);
    try {
      await bloc.repository.payBooking(
        bookingId,
        Payment(
          id: _method == 0 ? 'card' : 'wallet',
          label: _method == 0 ? 'Credit Card' : 'Wallet',
        ),
      );
      if (!mounted) return;
      context.go('/book-referee/success');
    } catch (error) {
      if (!mounted) return;
      setState(() => _paying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    final isExtension = widget.isExtensionMock;
    final state = context.watch<BookingBloc>().state;
    final isReferee = state.bookingMode == BookingMode.choose;
    final amounts = isExtension ? null : pfAmountsFromState(state);
    final refereeName = _knownRefereeName(state);
    final sport =
        state.selectedSport?.name ?? state.bookingDetails?.sport ?? 'Sport';
    final venue = state.confirmedLocation?.venue ??
        state.selectedLocation?.venue ??
        state.bookingDetails?.venue;
    final area = state.confirmedLocation?.area ?? state.selectedLocation?.area;

    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: isExtension ? 'Pay For Extension' : 'Payment',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
            children: [
              if (isExtension)
                const ExtensionPaymentSummary()
              else if (isReferee && refereeName != null)
                PfRefereeHeaderCard(
                  name: refereeName,
                  sport: state.selectedReferee?.sport ?? sport,
                  paymentVariant: true,
                  venue: venue,
                  area: area,
                )
              else
                BookingVenueCard(
                  sport: sport,
                  venue: venue ?? 'Venue to be confirmed',
                  area: area ?? '',
                ),
              if (!isExtension) ...[
                SizedBox(height: gap.space20),
                if (isReferee && refereeName != null)
                  PfTotalAmountCard(totalValue: amounts?.totalLabel ?? '\u2014')
                else
                  PfTotalAmountCard(
                    topLabel: 'Referee',
                    topValue: refereeName ?? 'To Be Assigned',
                    totalValue: amounts?.totalLabel ?? '\u2014',
                  ),
                SizedBox(height: gap.space20),
              ] else
                SizedBox(height: gap.space20),
              PfPaymentMethods(
                method: _method,
                onChanged: (value) => setState(() => _method = value),
              ),
              SizedBox(height: gap.space30),
              Center(
                child: PfGradientCta(
                  label: isExtension
                      ? 'Pay ${kMockExtension.total}'
                      : (amounts != null ? 'Pay ${amounts.totalLabel}' : 'Pay'),
                  busyLabel: 'Processing\u2026',
                  busy: _paying,
                  enabled: !_paying,
                  onTap: _paying ? null : _pay,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A real referee name from state, or null when the booking is still
  /// unassigned (quick branch) / placeholders from mock creation.
  String? _knownRefereeName(BookingState state) {
    final selected = state.selectedReferee?.name;
    if (selected != null && selected.isNotEmpty) return selected;
    final booked = state.bookingDetails?.refereeName;
    if (booked == null || booked.isEmpty) return null;
    const placeholders = {'Awaiting referee', 'Assigned Referee'};
    if (placeholders.contains(booked)) return null;
    return booked;
  }
}
