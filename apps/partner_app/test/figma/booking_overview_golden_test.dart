import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partner_app/features/referee_booking/application/booking_bloc.dart';
import 'package:partner_app/features/referee_booking/application/booking_repository.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/booking_overview_screen.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  // Rebuilt to Figma 04 (Book A Referee overview with bookings list):
  // the screen now reads bookings/referees from BookingBloc, so the
  // harness provides it (MockBookingRepository.instant, fixed data).
  testWidgets('Booking overview (Figma 04) 390x844 reference render',
      (tester) async {
    await _loadFonts();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final bloc = BookingBloc(MockBookingRepository.instant(seed: 1), clock: () => DateTime(2026, 11, 16))
      ..add(const BookingLoad());

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: SportoTheme.darkTheme,
        home: BlocProvider<BookingBloc>.value(
          value: bloc,
          child: const BookingOverviewScreen(),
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
    await expectLater(
      find.byType(BookingOverviewScreen),
      matchesGoldenFile('goldens/booking_overview_390x844.png'),
    );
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
