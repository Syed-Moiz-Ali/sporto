import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:partner_app/features/referee_booking/application/booking_bloc.dart';
import 'package:partner_app/features/referee_booking/application/booking_models.dart';
import 'package:partner_app/features/referee_booking/application/booking_repository.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/booking_success_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/confirm_booking_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/extension_success_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/payment_screen.dart';
import 'package:ui_kit/ui_kit.dart';

/// Fake repository: created booking carries the ₹385 total (Figma 11/12),
/// payment calls are recorded, and [payError] simulates a server-side
/// failure such as insufficient wallet balance (422).
class _FakeRepo implements BookingRepository {
  double createdPrice = 385;
  String createdRefereeName = 'Awaiting referee';
  Object? payError;
  String? paidBookingId;
  Payment? paidMethod;
  int payCalls = 0;

  @override
  Future<List<Booking>> fetchBookings() async => const [];

  @override
  Future<List<Sport>> fetchSports() async =>
      const [Sport(id: '1', name: 'Cricket')];

  @override
  Future<List<Referee>> discoverReferees({
    required int sportId,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
  }) async =>
      const [];

  @override
  Future<BookingQuote> fetchQuote({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  }) async {
    // Deterministic fake quote: direct branch mirrors the seeded referee
    // fee (400 + 40), quick mirrors the created-booking total (350 + 35).
    if (refereeId != null) {
      return const BookingQuote(refereeFee: 400, platformFee: 40, total: 440);
    }
    return const BookingQuote(refereeFee: 350, platformFee: 35, total: 385);
  }

  @override
  Future<Booking> getBooking(String bookingId) async {
    return Booking(
      id: bookingId,
      status: BookingStatus.ongoing,
      refereeName: 'Suresh Reddy',
      sport: 'Cricket',
      level: 3,
      durationLabel: '2 Hours',
      dateLabel: '2026-08-24',
      timeLabel: '17:00',
      price: 400.4,
      venue: 'Kompally Turf Arena',
      refereeFee: 400,
      platformFee: 0.4,
      durationMinutes: 120,
      scheduledStartAt: '2026-08-24T17:00:00+05:30',
      scheduledEndAt: '2026-08-24T19:00:00+05:30',
    );
  }

  String? extendedBookingId;
  int? extendedHours;
  bool extensionAvailable = true;
  String? extensionUnavailableReason;
  int extensionQuoteCalls = 0;
  int? extensionQuoteHours;

  @override
  Future<ExtensionQuote> fetchExtensionQuote(
    String bookingId,
    int additionalHours,
  ) async {
    extensionQuoteCalls++;
    extensionQuoteHours = additionalHours;
    return ExtensionQuote(
      available: extensionAvailable,
      maxAdditionalHours: 12,
      unavailableReason: extensionUnavailableReason,
      refereeFee: 600,
      platformFee: 0.6,
      total: 600.6,
      startAt: '2026-08-24T19:00:00+05:30',
      endAt: '2026-08-24T22:00:00+05:30',
    );
  }

  @override
  Future<Booking> extendBooking(String bookingId, int additionalHours) async {
    extendedBookingId = bookingId;
    extendedHours = additionalHours;
    return const Booking(
      id: '99',
      status: BookingStatus.upcoming,
      refereeName: 'Suresh Reddy',
      sport: 'Cricket',
      level: 3,
      durationLabel: '3 Hours',
      dateLabel: '2026-08-24',
      timeLabel: '19:00',
      price: 600.6,
      venue: 'Kompally Turf Arena',
      refereeFee: 600,
      platformFee: 0.6,
      durationMinutes: 180,
      scheduledStartAt: '2026-08-24T19:00:00+05:30',
      scheduledEndAt: '2026-08-24T22:00:00+05:30',
    );
  }

  @override
  Future<List<Referee>> fetchReferees() async => const [];

  @override
  Future<Booking> confirmBooking(Booking draft) async => draft;

  @override
  Future<void> payBooking(String bookingId, Payment method) async {
    payCalls++;
    paidBookingId = bookingId;
    paidMethod = method;
    if (payError != null) throw payError!;
  }

  @override
  Future<void> submitReview(String bookingId, Rating rating) async {}

  @override
  Future<Booking> createBooking({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  }) async {
    return Booking(
      id: 'REF-61307662',
      status: BookingStatus.upcoming,
      refereeName: createdRefereeName,
      sport: 'Cricket',
      level: 3,
      durationLabel: '2 Hours',
      dateLabel: bookingDate,
      timeLabel: startTime,
      price: createdPrice,
      venue: venueName,
      refereeFee: 400,
      platformFee: 0.4,
      durationMinutes: durationMinutes,
      scheduledStartAt: '2026-08-24T17:00:00+05:30',
      scheduledEndAt: '2026-08-24T19:00:00+05:30',
    );
  }
}

const _suresh = Referee(
  id: 'r1',
  name: 'Suresh Reddy',
  sport: 'Cricket',
  level: 3,
  rating: 4.8,
  matches: 34,
  pricePerMatch: 400,
  distanceKm: 2.4,
);

BookingBloc _bloc(_FakeRepo repo) {
  final bloc = BookingBloc(repo);
  bloc
    ..add(const BookingLoad())
    ..add(const BookingSelectSport(Sport(id: '1', name: 'Cricket')))
    ..add(const BookingSelectLocation(Location(
      id: 'l1',
      venue: 'KPHB Indoor Stadium',
      area: 'Kompally, Hyderabad',
    )))
    ..add(const BookingConfirmLocation())
    ..add(const BookingSelectDate('24 Aug 2026'))
    ..add(const BookingSelectTime('5:00 PM'))
    ..add(const BookingSelectDuration('2 Hours'));
  return bloc;
}

Future<void> _seedBooking(WidgetTester tester, BookingBloc bloc) async {
  await tester.runAsync(() async {
    bloc.add(const BookingConfirm());
    await bloc.stream
        .firstWhere((s) => s.bookingDetails != null)
        .timeout(const Duration(seconds: 5));
  });
}

GoRouter _router({String initial = '/book-referee/confirm'}) => GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
            path: '/book-referee/confirm',
            builder: (c, s) => const ConfirmBookingScreen()),
        GoRoute(
            path: '/book-referee/payment',
            builder: (c, s) => const PaymentScreen()),
        GoRoute(
            path: '/book-referee/payment-extension',
            builder: (c, s) => const PaymentScreen(isExtension: true)),
        GoRoute(
            path: '/book-referee/success',
            builder: (c, s) => const BookingSuccessScreen()),
        GoRoute(
            path: '/book-referee/extension-success',
            builder: (c, s) => const ExtensionSuccessScreen()),
        GoRoute(
            path: '/book-referee/bookings',
            builder: (c, s) => const Text('BOOKINGS')),
        GoRoute(path: '/', builder: (c, s) => const Text('HOME')),
      ],
    );

Future<void> _pumpRouter(
  WidgetTester tester,
  BookingBloc bloc, {
  String initial = '/book-referee/confirm',
  Size size = const Size(390, 844),
}) async {
  await _loadFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    BlocProvider<BookingBloc>.value(
      value: bloc,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: SportoTheme.darkTheme,
        routerConfig: _router(initial: initial),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump();
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage(
        'assets/referee_booking/images/avatar_referee.png',
        package: 'ui_kit',
      ),
      tester.element(find.byType(MaterialApp)),
    );
  });
  await tester.pump();
}

Future<void> _pumpPlain(
  WidgetTester tester,
  BookingBloc bloc,
  Widget child, {
  Size size = const Size(390, 844),
}) async {
  await _loadFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: SportoTheme.darkTheme,
      home: BlocProvider<BookingBloc>.value(value: bloc, child: child),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump();
  // Deterministic goldens: the referee avatar asset must be rasterized
  // before capture (same precache as _pumpRouter).
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage(
        'assets/referee_booking/images/avatar_referee.png',
        package: 'ui_kit',
      ),
      tester.element(find.byType(MaterialApp)),
    );
  });
  await tester.pump();
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  group('Confirm Booking (Figma 11 quick / 33 direct)', () {
    testWidgets('quick: venue, location strip, live quote breakdown',
        (tester) async {
      final repo = _FakeRepo();
      await _pumpRouter(tester, _bloc(repo));

      expect(find.text('Confirm Booking'), findsOneWidget);
      expect(find.text('KPHB Indoor Stadium'), findsWidgets);
      expect(find.text('Kompally, Hyderabad'), findsWidgets);
      expect(find.text('24 Aug 2026'), findsOneWidget);
      expect(find.text('5:00 PM'), findsOneWidget);
      expect(find.text('2 Hours'), findsOneWidget);
      expect(find.textContaining('Hourly'), findsOneWidget);
      expect(find.textContaining('This is a Quick Booking'), findsOneWidget);
      expect(find.text('Payment'), findsOneWidget);
      expect(find.text('Referee Fee'), findsOneWidget);
      expect(find.text('Platform Fee'), findsOneWidget);
      // Live quote (fake) loaded on entry drives the breakdown.
      expect(find.text('\u20B9350'), findsOneWidget);
      expect(find.text('\u20B935'), findsOneWidget);
      expect(find.text('\u20B9385'), findsOneWidget);
      expect(find.text('Proceed To Booking'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('quick: Proceed creates booking then lands on Payment (₹385)',
        (tester) async {
      final repo = _FakeRepo();
      await _pumpRouter(tester, _bloc(repo));

      await tester.tap(find.text('Proceed To Booking'));
      await _settle(tester);

      expect(find.byType(PaymentScreen), findsOneWidget);
      expect(find.text('Total Amount'), findsOneWidget);
      expect(find.text('\u20B9385'), findsOneWidget);
      expect(find.text('To Be Assigned'), findsOneWidget);
      expect(find.text('Pay \u20B9385'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('direct: referee header + Confirm & Pay ₹440 from state',
        (tester) async {
      final repo = _FakeRepo()..createdRefereeName = 'Vijay Mohan';
      final bloc = _bloc(repo)
        ..add(const BookingChooseMode(BookingMode.choose))
        ..add(const BookingSelectReferee(Referee(
          id: '7',
          name: 'Vijay Mohan',
          sport: 'Cricket',
          level: 3,
          rating: 4.8,
          matches: 34,
          pricePerMatch: 400,
          distanceKm: 4.2,
        )));
      await _pumpRouter(tester, bloc);

      expect(find.text('Booking Summary'), findsOneWidget);
      expect(find.text('Vijay Mohan'), findsOneWidget);
      expect(find.text('Available'), findsOneWidget);
      expect(find.text('\u20B9400'), findsOneWidget);
      expect(find.text('\u20B940'), findsOneWidget);
      expect(find.text('\u20B9440'), findsOneWidget);
      expect(find.text('Confirm & Pay \u20B9440'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Payment (Figma 12)', () {
    testWidgets('Credit Card is honestly unavailable; Wallet/G Pay pays',
        (tester) async {
      final repo = _FakeRepo();
      final bloc = _bloc(repo);
      await _seedBooking(tester, bloc);
      await _pumpRouter(tester, bloc, initial: '/book-referee/payment');

      expect(find.text('Pay \u20B9385'), findsOneWidget);
      await tester.tap(find.text('Credit Card'));
      await _settle(tester);
      await tester.tap(find.text('Pay \u20B9385'));
      await _settle(tester);

      // Card is Figma-only: nothing is charged and no success is shown.
      expect(repo.payCalls, 0);
      expect(find.byType(PaymentScreen), findsOneWidget);
      expect(find.byType(BookingSuccessScreen), findsNothing);
      expect(
        find.textContaining('Credit Card payments are not available yet'),
        findsOneWidget,
      );

      // Let the snackbar clear so it cannot cover the wallet controls.
      await tester.pump(const Duration(seconds: 5));
      await _settle(tester);

      // Wallet via G Pay row.
      await tester.tap(find.text('G Pay'));
      await _settle(tester);
      await tester.tap(find.text('Pay \u20B9385'));
      await _settle(tester);
      expect(repo.payCalls, 1);
      expect(repo.paidMethod?.id, 'wallet');
      expect(find.byType(BookingSuccessScreen), findsOneWidget);
      expect(find.text('REFEREE FOUND!'), findsOneWidget);
    });

    testWidgets('insufficient balance surfaces error and stays on Payment',
        (tester) async {
      final repo = _FakeRepo()
        ..payError = Exception('422 Insufficient wallet balance');
      final bloc = _bloc(repo);
      await _seedBooking(tester, bloc);
      await _pumpRouter(tester, bloc, initial: '/book-referee/payment');

      await tester.tap(find.text('Pay \u20B9385'));
      await _settle(tester);

      expect(repo.payCalls, 1);
      expect(find.byType(PaymentScreen), findsOneWidget);
      expect(find.byType(BookingSuccessScreen), findsNothing);
      expect(find.textContaining('Payment failed'), findsOneWidget);
      expect(
          find.textContaining('Insufficient wallet balance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no booking yet: total is a dash, nothing invented',
        (tester) async {
      await _pumpRouter(tester, _bloc(_FakeRepo()),
          initial: '/book-referee/payment');

      expect(find.text('\u2014'), findsWidgets);
      expect(find.text('Pay'), findsOneWidget);
      expect(find.text('To Be Assigned'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Booking Success (Figma 13)', () {
    testWidgets('shows real booking + referee data from state', (tester) async {
      final repo = _FakeRepo()..createdRefereeName = 'Suresh Reddy';
      final bloc = _bloc(repo)..add(const BookingSelectReferee(_suresh));
      await _seedBooking(tester, bloc);
      await _pumpRouter(tester, bloc, initial: '/book-referee/success');

      expect(find.text('REFEREE FOUND!'), findsOneWidget);
      expect(find.text('REF-61307662'), findsOneWidget);
      expect(find.text('Booking Confirmed'), findsOneWidget);
      expect(find.text('Suresh Reddy'), findsOneWidget);
      expect(find.text('4.8'), findsOneWidget);
      expect(find.text('3 Level'), findsOneWidget);
      expect(find.text('34 matches'), findsOneWidget);
      expect(find.text('2.4 km'), findsOneWidget);
      expect(find.text('24 Aug 2026'), findsOneWidget);
      expect(find.text('View My Bookings'), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('unassigned quick booking omits referee card', (tester) async {
      final repo = _FakeRepo(); // createdRefereeName = 'Awaiting referee'
      final bloc = _bloc(repo);
      await _seedBooking(tester, bloc);
      await _pumpRouter(tester, bloc, initial: '/book-referee/success');

      expect(find.text('REFEREE FOUND!'), findsOneWidget);
      expect(find.text('REF-61307662'), findsOneWidget);
      expect(find.text('Awaiting referee'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Extension payment + success (Figma 51/52)', () {
    testWidgets('extension payment shows breakdown then navigates to success',
        (tester) async {
      final repo = _FakeRepo();
      final bloc = _bloc(repo);
      await _seedBooking(tester, bloc);
      await _pumpRouter(tester, bloc,
          initial: '/book-referee/payment-extension');

      expect(find.text('Pay For Extension'), findsOneWidget);
      expect(find.text('Extension Time'), findsOneWidget);
      expect(find.text('Referee Fee x 3'), findsOneWidget);
      expect(find.text('Platform Fee'), findsOneWidget);
      // Parent rate 400/2h -> x3h = 600 (+0.6 platform) = 600.6.
      expect(find.text('\u20B9600.6'), findsWidgets);
      expect(find.text('Credit Card'), findsOneWidget);
      expect(find.text('G Pay'), findsOneWidget);
      expect(find.text('Add UPI'), findsOneWidget);
      expect(find.text('Add New Wallet'), findsOneWidget);
      expect(find.text('Pay \u20B9600.6'), findsOneWidget);

      await tester.ensureVisible(find.text('Pay \u20B9600.6'));
      await tester.tap(find.text('Pay \u20B9600.6'));
      await _settle(tester);

      expect(repo.extensionQuoteHours, 3);
      expect(repo.extendedHours, 3);
      expect(repo.extendedBookingId, 'REF-61307662');
      expect(repo.paidBookingId, '99');
      expect(repo.paidMethod?.id, 'wallet');
      expect(find.byType(ExtensionSuccessScreen), findsOneWidget);
      expect(find.text('YOUR BOOKING HAS BEEN ACCEPTED'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'unavailable extension shows the reason, extends and pays nothing',
        (tester) async {
      final repo = _FakeRepo()
        ..extensionAvailable = false
        ..extensionUnavailableReason = 'Maximum extension duration reached';
      final bloc = _bloc(repo);
      await _seedBooking(tester, bloc);
      await _pumpRouter(tester, bloc,
          initial: '/book-referee/payment-extension');

      await tester.ensureVisible(find.text('Pay \u20B9600.6'));
      await tester.tap(find.text('Pay \u20B9600.6'));
      await _settle(tester);

      expect(repo.extensionQuoteCalls, 1);
      expect(repo.extendedHours, isNull);
      expect(repo.payCalls, 0);
      expect(
        find.text('Maximum extension duration reached'),
        findsOneWidget,
      );
      expect(find.byType(PaymentScreen), findsOneWidget);
      expect(find.byType(ExtensionSuccessScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('extension success shows real child booking values',
        (tester) async {
      final repo = _FakeRepo();
      final bloc = _bloc(repo);
      await _seedBooking(tester, bloc);
      final child = await repo.extendBooking('REF-61307662', 3);
      bloc.add(BookingSetExtensionBooking(child, paidVia: 'Wallet'));
      await _pumpPlain(tester, bloc, const ExtensionSuccessScreen());

      expect(find.text('YOUR BOOKING HAS BEEN ACCEPTED'), findsOneWidget);
      await tester.ensureVisible(find.text('Session Extended!'));
      await tester.pumpAndSettle();
      expect(find.text('Session Extended!'), findsOneWidget);
      await tester.ensureVisible(find.text('99'));
      await tester.pumpAndSettle();
      expect(find.text('99'), findsOneWidget);
      expect(find.textContaining('600.6'), findsWidgets);
      expect(find.text('Wallet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Overflow at 390x844 and 360x800', () {
    final sizes = [const Size(390, 844), const Size(360, 800)];

    testWidgets('confirm + payment + success survive both sizes',
        (tester) async {
      for (final size in sizes) {
        final repo = _FakeRepo()..createdRefereeName = 'Suresh Reddy';
        final bloc = _bloc(repo)..add(const BookingSelectReferee(_suresh));
        await _seedBooking(tester, bloc);

        await _pumpPlain(tester, bloc, const ConfirmBookingScreen(),
            size: size);
        expect(tester.takeException(), isNull,
            reason: 'confirm overflow at $size');

        await _pumpPlain(tester, bloc, const PaymentScreen(), size: size);
        expect(tester.takeException(), isNull,
            reason: 'payment overflow at $size');

        await _pumpPlain(tester, bloc, const BookingSuccessScreen(),
            size: size);
        expect(tester.takeException(), isNull,
            reason: 'success overflow at $size');
      }
    });

    testWidgets('extension payment + success survive both sizes',
        (tester) async {
      for (final size in sizes) {
        final bloc = _bloc(_FakeRepo());
        await _pumpPlain(tester, bloc, const PaymentScreen(isExtension: true),
            size: size);
        expect(tester.takeException(), isNull,
            reason: 'extension payment overflow at $size');

        await _pumpPlain(tester, bloc, const ExtensionSuccessScreen(),
            size: size);
        expect(tester.takeException(), isNull,
            reason: 'extension success overflow at $size');
      }
    });
  });

  group('Goldens (partner_flow_goldens)', () {
    testWidgets('pf11 confirm quick', (tester) async {
      await _pumpPlain(
          tester, _bloc(_FakeRepo()), const ConfirmBookingScreen());
      await expectLater(
        find.byType(ConfirmBookingScreen),
        matchesGoldenFile('partner_flow_goldens/pf11_confirm_390.png'),
      );
    });

    testWidgets('pf12 payment quick', (tester) async {
      final bloc = _bloc(_FakeRepo());
      await _seedBooking(tester, bloc);
      await _pumpPlain(tester, bloc, const PaymentScreen());
      await expectLater(
        find.byType(PaymentScreen),
        matchesGoldenFile('partner_flow_goldens/pf12_payment_390.png'),
      );
    });

    testWidgets('pf success quick', (tester) async {
      final repo = _FakeRepo()..createdRefereeName = 'Suresh Reddy';
      final bloc = _bloc(repo)..add(const BookingSelectReferee(_suresh));
      await _seedBooking(tester, bloc);
      await _pumpPlain(tester, bloc, const BookingSuccessScreen());
      await expectLater(
        find.byType(BookingSuccessScreen),
        matchesGoldenFile('partner_flow_goldens/pf_success_390.png'),
      );
    });

    testWidgets('pf extension payment', (tester) async {
      final bloc = _bloc(_FakeRepo()..createdRefereeName = 'Suresh Reddy');
      await _seedBooking(tester, bloc);
      await _pumpPlain(tester, bloc, const PaymentScreen(isExtension: true));
      await expectLater(
        find.byType(PaymentScreen),
        matchesGoldenFile('partner_flow_goldens/pf_extension_payment_390.png'),
      );
    });

    testWidgets('pf extension success', (tester) async {
      final repo = _FakeRepo();
      final bloc = _bloc(repo);
      await _seedBooking(tester, bloc);
      final child = await repo.extendBooking('REF-61307662', 3);
      bloc.add(BookingSetExtensionBooking(child, paidVia: 'Wallet'));
      await _pumpPlain(tester, bloc, const ExtensionSuccessScreen());
      await expectLater(
        find.byType(ExtensionSuccessScreen),
        matchesGoldenFile('partner_flow_goldens/pf_extension_success_390.png'),
      );
    });
  });
}

Future<void> _loadFonts() async {
  for (final font in const {
    'MaterialIcons': ['fonts/MaterialIcons-Regular.otf'],
    'packages/ui_kit/Quicksand': [
      'packages/ui_kit/assets/fonts/Quicksand-Regular.ttf',
      'packages/ui_kit/assets/fonts/Quicksand-Medium.ttf',
      'packages/ui_kit/assets/fonts/Quicksand-SemiBold.ttf',
      'packages/ui_kit/assets/fonts/Quicksand-Bold.ttf',
    ],
  }.entries) {
    final loader = FontLoader(font.key);
    for (final asset in font.value) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}
