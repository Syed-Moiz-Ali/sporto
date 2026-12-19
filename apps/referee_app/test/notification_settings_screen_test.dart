import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/features/notifications/presentation/notification_models.dart';
import 'package:referee_app/features/notifications/presentation/screens/notification_category_screen.dart';
import 'package:referee_app/features/notifications/presentation/screens/notification_settings_screen.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

Widget _app(Widget home) {
  return MaterialApp(
    theme: SportoTheme.darkTheme,
    home: home,
  );
}

/// Mirrors the live GET /v1/referee/notification-preferences payload.
List<RefereeNotificationCategory> _apiCategories() => const [
      RefereeNotificationCategory(
        id: 'match',
        title: 'Matches',
        description: 'Match invitations and match updates.',
      ),
      RefereeNotificationCategory(
        id: 'tournament',
        title: 'Tournaments',
        description: 'Tournament updates.',
        isEnabled: true,
      ),
      RefereeNotificationCategory(
        id: 'team',
        title: 'Teams',
        description: 'Team updates.',
      ),
      RefereeNotificationCategory(
        id: 'payments',
        title: 'Payments',
        description: 'Payment and earnings updates.',
      ),
      RefereeNotificationCategory(
        id: 'others',
        title: 'Others',
        description: 'Other optional updates.',
      ),
    ];

bool _toggleValue(WidgetTester tester, String id) {
  final Semantics semantics = tester.widget<Semantics>(
    find.byKey(ValueKey<String>('notification_toggle_$id')),
  );
  return semantics.properties.toggled ?? false;
}

void _setSmallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _settings({Object? loadError}) {
  return NotificationSettingsScreen(
    loader: () async {
      if (loadError != null) throw loadError;
      return _apiCategories();
    },
    saver: (_, __) async {},
  );
}

void main() {
  group('NotificationSettingsScreen', () {
    testWidgets('renders title, subtitle and all five API category rows',
        (tester) async {
      await tester.pumpWidget(_app(_settings()));
      await tester.pumpAndSettle();

      expect(find.text('Notification Settings'), findsOneWidget);
      expect(
        find.text('Choose what you want to be notified about.'),
        findsOneWidget,
      );

      for (final apiId in const [
        'match',
        'tournament',
        'team',
        'payments',
        'others',
      ]) {
        expect(
          find.byKey(ValueKey<String>('notification_row_$apiId')),
          findsOneWidget,
          reason: 'Missing $apiId row',
        );
      }
      expect(find.text('Matches'), findsOneWidget);
      expect(find.text('Match invitations and match updates.'), findsOneWidget);
      expect(find.text('Payments'), findsOneWidget);

      final Semantics matchRow = tester.widget<Semantics>(
        find.byKey(const ValueKey<String>('notification_row_match')),
      );
      expect(matchRow.properties.button, isTrue);
      expect(matchRow.properties.label, contains('Matches'));
      expect(matchRow.properties.onTap, isNotNull);
    });

    testWidgets('has an accessible back affordance', (tester) async {
      await tester.pumpWidget(_app(_settings()));
      await tester.pumpAndSettle();

      final Semantics back = tester.widget<Semantics>(
        find.byKey(const ValueKey<String>('notification_back_button')),
      );
      expect(back.properties.label, 'Back');
      expect(back.properties.button, isTrue);
      expect(back.properties.onTap, isNotNull);

      final Size backTarget = tester.getSize(
        find.byKey(const ValueKey<String>('notification_back_button')),
      );
      expect(backTarget.width, greaterThanOrEqualTo(44));
      expect(backTarget.height, greaterThanOrEqualTo(44));

      final Size rowTarget = tester.getSize(
        find.byKey(const ValueKey<String>('notification_row_match')),
      );
      expect(rowTarget.height, greaterThanOrEqualTo(44));
    });

    testWidgets('load failure shows retry', (tester) async {
      await tester.pumpWidget(
        _app(_settings(loadError: Exception('offline'))),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Could not load notification settings.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('tapping a category row opens the category screen',
        (tester) async {
      await tester.pumpWidget(_app(_settings()));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('notification_row_tournament')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NotificationCategoryScreen), findsOneWidget);
      expect(find.text('Tournaments'), findsWidgets);
      expect(find.text('Tournament updates.'), findsOneWidget);
      expect(_toggleValue(tester, 'tournament'), isTrue);
      expect(
        find.byKey(const ValueKey<String>('notification_back_button')),
        findsOneWidget,
      );
    });

    testWidgets('back button returns to the settings list', (tester) async {
      await tester.pumpWidget(_app(_settings()));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('notification_row_team')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NotificationCategoryScreen), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('notification_back_button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NotificationCategoryScreen), findsNothing);
      expect(find.byType(NotificationSettingsScreen), findsOneWidget);
    });

    testWidgets('category toggle persists through the saver seam',
        (tester) async {
      final saves = <(String, bool)>[];
      await tester.pumpWidget(
        _app(
          NotificationSettingsScreen(
            loader: () async => _apiCategories(),
            saver: (id, enabled) async {
              saves.add((id, enabled));
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('notification_row_match')),
      );
      await tester.pumpAndSettle();
      expect(_toggleValue(tester, 'match'), isFalse);

      await tester.tap(
        find.byKey(const ValueKey<String>('notification_toggle_match')),
      );
      await tester.pumpAndSettle();

      expect(saves, [('match', true)]);
      expect(_toggleValue(tester, 'match'), isTrue);
    });

    testWidgets('does not overflow on a 320 px wide phone', (tester) async {
      _setSmallPhone(tester);
      await tester.pumpWidget(_app(_settings()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey<String>('notification_row_payments')),
        findsOneWidget,
      );
    });

    testWidgets('does not overflow on a 430 px wide phone', (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_app(_settings()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.byKey(const ValueKey<String>('notification_row_payments')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(NotificationCategoryScreen), findsOneWidget);
      expect(_toggleValue(tester, 'payments'), isFalse);
    });
  });

  group('NotificationCategoryScreen', () {
    testWidgets('shows API title/description and master switch state',
        (tester) async {
      final saves = <(String, bool)>[];
      await tester.pumpWidget(
        _app(
          NotificationCategoryScreen(
            apiId: 'match',
            title: 'Matches',
            description: 'Match invitations and match updates.',
            initialEnabled: true,
            saver: (id, enabled) async {
              saves.add((id, enabled));
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Matches'), findsWidgets);
      expect(
        find.text('Match invitations and match updates.'),
        findsWidgets,
      );
      expect(_toggleValue(tester, 'match'), isTrue);

      final Semantics toggle = tester.widget<Semantics>(
        find.byKey(const ValueKey<String>('notification_toggle_match')),
      );
      expect(toggle.properties.label, 'Matches');
      expect(toggle.properties.onTap, isNotNull);

      final Size rowTarget = tester.getSize(
        find.byKey(
          const ValueKey<String>('notification_pref_row_match'),
        ),
      );
      expect(rowTarget.height, greaterThanOrEqualTo(44));

      await tester.tap(
        find.byKey(const ValueKey<String>('notification_toggle_match')),
      );
      await tester.pumpAndSettle();
      expect(saves, [('match', false)]);
      expect(_toggleValue(tester, 'match'), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping the row toggles the master switch', (tester) async {
      final saves = <(String, bool)>[];
      await tester.pumpWidget(
        _app(
          NotificationCategoryScreen(
            apiId: 'others',
            title: 'Others',
            description: 'Other optional updates.',
            initialEnabled: false,
            saver: (id, enabled) async {
              saves.add((id, enabled));
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(
          const ValueKey<String>('notification_pref_row_others'),
        ),
      );
      await tester.pumpAndSettle();

      expect(saves, [('others', true)]);
      expect(_toggleValue(tester, 'others'), isTrue);
    });

    testWidgets('save failure reverts the switch and shows a snackbar',
        (tester) async {
      await tester.pumpWidget(
        _app(
          NotificationCategoryScreen(
            apiId: 'team',
            title: 'Teams',
            description: 'Team updates.',
            initialEnabled: false,
            saver: (_, __) async {
              throw Exception('offline');
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('notification_toggle_team')),
      );
      await tester.pumpAndSettle();

      expect(_toggleValue(tester, 'team'), isFalse);
      expect(
        find.text('Could not update setting. Please try again.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('loads its own state by category when values are omitted',
        (tester) async {
      await tester.pumpWidget(
        _app(
          NotificationCategoryScreen(
            category: NotificationCategory.registration,
            loader: () async => _apiCategories(),
            saver: (_, __) async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // registration maps to the server `payments` category.
      expect(find.text('Payments'), findsWidgets);
      expect(_toggleValue(tester, 'payments'), isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow on a 320 px wide phone', (tester) async {
      _setSmallPhone(tester);
      await tester.pumpWidget(
        _app(
          const NotificationCategoryScreen(
            apiId: 'match',
            title: 'Matches',
            description: 'Match invitations and match updates.',
            initialEnabled: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(
          const ValueKey<String>('notification_toggle_match'),
        ),
        findsOneWidget,
      );
    });
  });
}
