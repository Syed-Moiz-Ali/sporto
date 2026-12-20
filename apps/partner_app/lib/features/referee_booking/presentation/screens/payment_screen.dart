import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/booking_time_format.dart';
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
///   Total comes from [pfAmountsFromState] (live quote, else the created
///   booking's fee split); `—` when neither exists yet.
/// * extension — "Pay For Extension" (Figma 51): the summary is built
///   from the parent booking loaded via `repository.getBooking` (fee
///   estimate = parent rate × hours). Paying first asks the read-only
///   extension quote (`POST .../{id}/extension-quote`), refuses honestly
///   when the backend reports the duration unavailable, and only then
///   calls the real `extendBooking` endpoint (`POST .../{id}/extend`),
///   which creates a linked PENDING_PAYMENT child booking, and pays that
///   child from the wallet → extension success with the child's values.
///
/// Payment wiring: wallet is the only implemented method. Wallet calls
/// `repository.payBooking(id, Payment(id: 'wallet'))` which the API
/// repository routes to `payPartnerBookingWallet`. Selecting Credit Card
/// shows an honest "not available" message instead of attempting an
/// external payment the backend cannot process. Failures (e.g.
/// insufficient wallet balance, 422) surface as an honest snackbar and
/// never navigate to success.
class PaymentScreen extends StatefulWidget {
  /// When true, render the Figma 51 extension variant for [bookingId]
  /// (or the bloc's current booking when no id is given).
  final bool isExtension;

  /// Parent booking to extend (details screen passes `?id=`).
  final String? bookingId;

  const PaymentScreen({
    super.key,
    this.isExtension = false,
    this.bookingId,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  int _method = 1; // 0 = Credit Card, 1 = Wallet (G Pay default per Figma)
  bool _paying = false;
  Booking? _parent;
  bool _parentLoading = false;

  /// Extension length from the Figma 51 frame (`Referee Fee x 3`).
  static const int _additionalHours = 3;

  @override
  void initState() {
    super.initState();
    if (widget.isExtension) _loadParent();
  }

  Future<void> _loadParent() async {
    final bloc = context.read<BookingBloc>();
    final current = bloc.state.bookingDetails;
    final wantedId = widget.bookingId;
    if (current != null && (wantedId == null || current.id == wantedId)) {
      setState(() => _parent = current);
      return;
    }
    if (wantedId == null) return;
    setState(() => _parentLoading = true);
    try {
      final parent = await bloc.repository.getBooking(wantedId);
      if (!mounted) return;
      setState(() {
        _parent = parent;
        _parentLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _parentLoading = false);
    }
  }

  ({double? fee, double? platform, double? total}) _extensionEstimate(
    Booking? parent,
  ) {
    if (parent?.refereeFee == null ||
        parent?.durationMinutes == null ||
        parent!.durationMinutes! <= 0) {
      return (fee: null, platform: null, total: null);
    }
    double round2(double v) => (v * 100).round() / 100;
    final ratio = _additionalHours * 60 / parent.durationMinutes!;
    final fee = round2(parent.refereeFee! * ratio);
    final platform =
        parent.platformFee == null ? null : round2(parent.platformFee! * ratio);
    return (
      fee: fee,
      platform: platform,
      total: platform == null ? null : round2(fee + platform),
    );
  }

  String _extensionTimeLabel(Booking? parent) {
    final end = parseBookingIso(parent?.scheduledEndAt);
    if (end == null) return '\u2014';
    final extended = end.add(const Duration(hours: _additionalHours));
    return '${bookingClockLabel(end)} \u2192 ${bookingClockLabel(extended)}';
  }

  Future<void> _pay() async {
    // Wallet is the only implemented referee payment method; card/UPI/G Pay
    // are Figma-only and must fail honestly instead of pretending.
    if (_method != 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Credit Card payments are not available yet. '
            'Please pay from your wallet.',
          ),
        ),
      );
      return;
    }
    const wallet = Payment(id: 'wallet', label: 'Wallet');
    if (widget.isExtension) {
      final bloc = context.read<BookingBloc>();
      final parentId = widget.bookingId ??
          bloc.state.bookingDetails?.id ??
          (bloc.state.bookings.isNotEmpty
              ? bloc.state.bookings.first.id
              : null);
      if (parentId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Open a booking to extend it first.')),
        );
        return;
      }
      setState(() => _paying = true);
      Booking? child;
      try {
        // Read-only eligibility/price first: never create an extension the
        // backend already reports as unavailable.
        final quote = await bloc.repository.fetchExtensionQuote(
          parentId,
          _additionalHours,
        );
        if (!quote.available) {
          if (!mounted) return;
          setState(() => _paying = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                quote.unavailableReason ??
                    'This extension is not available for this booking.',
              ),
            ),
          );
          return;
        }
        child = await bloc.repository.extendBooking(
          parentId,
          _additionalHours,
        );
        await bloc.repository.payBooking(child.id, wallet);
      } catch (error) {
        if (!mounted) return;
        setState(() => _paying = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              child == null
                  ? 'Extension failed: $error'
                  : 'Extension created but payment failed: $error',
            ),
          ),
        );
        return;
      }
      bloc.add(
        BookingSetExtensionBooking(
          child,
          paidVia: wallet.label,
        ),
      );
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
      await bloc.repository.payBooking(bookingId, wallet);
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
    final isExtension = widget.isExtension;
    final state = context.watch<BookingBloc>().state;
    final isReferee = state.bookingMode == BookingMode.choose;
    final amounts = isExtension ? null : pfAmountsFromState(state);
    final estimate = _extensionEstimate(_parent);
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
                ExtensionPaymentSummary(
                  bookingRef: _parent == null ? null : 'REF-${_parent!.id}',
                  refereeName: _parentLoading
                      ? 'Loading\u2026'
                      : (_parent?.refereeName ?? 'Referee'),
                  sport: _parent?.sport ?? '',
                  venue: _parent?.venue ?? '',
                  dateLabel: bookingDateLabel(_parent?.scheduledStartAt) ??
                      _parent?.dateLabel,
                  extensionTimeLabel: _extensionTimeLabel(_parent),
                  refereeFeeLabel:
                      estimate.fee == null ? '\u2014' : pfRupees(estimate.fee!),
                  platformFeeLabel: estimate.platform == null
                      ? '\u2014'
                      : pfRupees(estimate.platform!),
                  totalLabel: estimate.total == null
                      ? '\u2014'
                      : pfRupees(estimate.total!),
                  additionalHours: _additionalHours,
                )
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
                      ? (estimate.total != null
                          ? 'Pay ${pfRupees(estimate.total!)}'
                          : 'Pay')
                      : (amounts?.total != null
                          ? 'Pay ${amounts!.totalLabel}'
                          : 'Pay'),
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
