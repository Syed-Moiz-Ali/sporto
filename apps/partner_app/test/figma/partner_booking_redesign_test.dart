import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partner_app/features/referee_booking/application/booking_bloc.dart';
import 'package:partner_app/features/referee_booking/application/booking_repository.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/booking_details_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/extension_success_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/payment_screen.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:partner_app/features/referee_booking/presentation/screens/booking_list_screen.dart';

Widget _wrap(BookingBloc bloc, Widget child) {
  return MaterialApp(
    theme: SportoTheme.darkTheme,
    home: BlocProvider<BookingBloc>.value(value: bloc, child: child),
  );
}

BookingBloc _bloc() {
  final bloc = BookingBloc(MockBookingRepository.instant(seed: 1))
    ..add(const BookingLoad());
  return bloc;
}

Future<void> _pumpList(WidgetTester tester, Widget widget) async {
  await _loadFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(widget);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Partner referee-booking redesign (Figma partner_refree_booking)', () {
    testWidgets('Booking list shows 3 tabs + banner + cards', (tester) async {
      await _pumpList(tester, _wrap(_bloc(), const BookingListScreen()));
      // Let the avatar raster resolve as in the golden test.
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage(
            'assets/referee_booking/images/avatar_referee.png',
            package: 'ui_kit',
          ),
          tester.element(find.byType(BookingListScreen)),
        );
      });
      await tester.pump();

      expect(find.text('Book A Referee'), findsWidgets);
      expect(find.text('Book Now'), findsOneWidget);
      expect(find.textContaining('Upcoming ('), findsOneWidget);
      expect(find.textContaining('Ongoing ('), findsOneWidget);
      expect(find.textContaining('Completed ('), findsOneWidget);
      expect(find.text('Confirmed'), findsWidgets);
      expect(find.text('Last Assigned'), findsOneWidget);
      await _scrollTo(tester, find.text('Last Assigned'));
      expect(find.text('View all'), findsWidgets);
      expect(find.text('Tournament'), findsOneWidget);
    });

    testWidgets('Booking details upcoming shows Start Session + Payment',
        (tester) async {
      await _pumpList(tester, _wrap(_bloc(), const BookingDetailsScreen()));

      expect(find.text('Booking Details'), findsOneWidget);
      await _scrollTo(tester, find.text('Payment'));
      expect(find.text('Payment'), findsOneWidget);
      expect(find.text('Total Paid'), findsOneWidget);
      await _scrollTo(tester, find.text('Start Session'));
      expect(find.text('Start Session'), findsOneWidget);
      await _scrollTo(tester, find.text('Extend Booking'));
      expect(find.text('Extend Booking'), findsOneWidget);
      await _scrollTo(tester, find.text('Cancel Booking'));
      expect(find.text('Cancel Booking'), findsOneWidget);
    });

    testWidgets('Booking details ongoing shows Extend + End session',
        (tester) async {
      final bloc = _bloc();
      bloc.add(const BookingSelectDetailsStatus(BookingDetailsStatus.ongoing));
      await _pumpList(tester, _wrap(bloc, const BookingDetailsScreen()));

      await _scrollTo(tester, find.text('Extend Booking'));
      expect(find.text('Extend Booking'), findsOneWidget);
      await _scrollTo(tester, find.text('End This Session?'));
      expect(find.text('End This Session?'), findsOneWidget);
      expect(find.text('Payment'), findsOneWidget);
    });

    testWidgets('Booking details completed hides Cancel (designer query)',
        (tester) async {
      final bloc = _bloc();
      bloc.add(
          const BookingSelectDetailsStatus(BookingDetailsStatus.completed));
      await _pumpList(tester, _wrap(bloc, const BookingDetailsScreen()));

      expect(find.text('Payment'), findsOneWidget);
      expect(find.text('Cancel Booking'), findsNothing);
    });

    testWidgets('Payment extension shows Figma 12 breakdown + Pay 1320',
        (tester) async {
      await _pumpList(
          tester, _wrap(_bloc(), const PaymentScreen(isExtensionMock: true)));

      expect(find.text('Pay For Extension'), findsOneWidget);
      expect(find.text('Extension Time'), findsOneWidget);
      expect(find.textContaining('7:00 PM'), findsWidgets);
      expect(find.text('Referee Fee x 3'), findsOneWidget);
      expect(find.text('Platform Fee 10%'), findsOneWidget);
      expect(find.textContaining('1320'), findsWidgets);
      expect(find.text('Credit Card'), findsOneWidget);
      await _scrollTo(tester, find.text('G Pay'));
      expect(find.text('G Pay'), findsOneWidget);
      await _scrollTo(tester, find.text('Add UPI'));
      expect(find.text('Add UPI'), findsOneWidget);
      await _scrollTo(tester, find.text('Add New Wallet'));
      expect(find.text('Add New Wallet'), findsOneWidget);
    });

    testWidgets('Extension success shows Figma 13 content', (tester) async {
      await _pumpList(
        tester,
        MaterialApp(
          theme: SportoTheme.darkTheme,
          home: const ExtensionSuccessScreen(),
        ),
      );

      expect(find.text('YOUR BOOKING HAS BEEN ACCEPTED'), findsOneWidget);
      await _scrollTo(tester, find.text('Session Extended!'));
      expect(find.text('Session Extended!'), findsOneWidget);
      await _scrollTo(tester, find.text('View My Bookings'));
      expect(find.text('View My Bookings'), findsOneWidget);
      await _scrollTo(tester, find.text('Back to Home'));
      expect(find.text('Back to Home'), findsOneWidget);
      await _scrollTo(tester, find.text('EXT-370236'));
      expect(find.text('EXT-370236'), findsOneWidget);
      expect(find.textContaining('1320'), findsWidgets);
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
