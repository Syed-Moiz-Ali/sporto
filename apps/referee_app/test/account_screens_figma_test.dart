import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/features/availability/application/weekly_availability_cubit.dart';
import 'package:referee_app/features/availability/presentation/screens/manage_availability_screen.dart';
import 'package:referee_app/features/bank/presentation/screens/add_bank_account_screen.dart';
import 'package:referee_app/features/bank/presentation/screens/bank_account_details_screen.dart';
import 'package:referee_app/features/bank/presentation/screens/bank_accounts_screen.dart';
import 'package:referee_app/features/bank/presentation/screens/bank_onboarding_screen.dart';
import 'package:referee_app/features/notifications/presentation/screens/notification_category_screen.dart';
import 'package:referee_app/features/notifications/presentation/screens/notification_settings_screen.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

const _weekdays = <RefereeWeekday>[
  RefereeWeekday(code: 'MONDAY', label: 'Monday'),
  RefereeWeekday(code: 'TUESDAY', label: 'Tuesday'),
  RefereeWeekday(code: 'WEDNESDAY', label: 'Wednesday'),
  RefereeWeekday(code: 'THURSDAY', label: 'Thursday'),
  RefereeWeekday(code: 'FRIDAY', label: 'Friday'),
  RefereeWeekday(code: 'SATURDAY', label: 'Saturday'),
  RefereeWeekday(code: 'SUNDAY', label: 'Sunday'),
];

const _days = <RefereeAvailabilityDay>[
  RefereeAvailabilityDay(day: 'MONDAY', label: 'Monday', isEnabled: true),
  RefereeAvailabilityDay(
    day: 'TUESDAY',
    label: 'Tuesday',
    isEnabled: false,
    hasConfiguredHours: true,
    hasEnabledSlots: true,
  ),
  RefereeAvailabilityDay(day: 'WEDNESDAY', label: 'Wednesday', isEnabled: true),
  RefereeAvailabilityDay(
    day: 'THURSDAY',
    label: 'Thursday',
    isEnabled: true,
    hasConfiguredHours: true,
    hasEnabledSlots: true,
  ),
  RefereeAvailabilityDay(day: 'FRIDAY', label: 'Friday', isEnabled: true),
  RefereeAvailabilityDay(day: 'SATURDAY', label: 'Saturday', isEnabled: true),
  RefereeAvailabilityDay(day: 'SUNDAY', label: 'Sunday', isEnabled: true),
];

const _slots = <RefereeAvailabilitySlot>[
  RefereeAvailabilitySlot(
    id: 1,
    day: 'TUESDAY',
    startTime: '10:00:00',
    endTime: '16:00:00',
    timezone: 'Asia/Kolkata',
  ),
  RefereeAvailabilitySlot(
    id: 2,
    day: 'TUESDAY',
    startTime: '10:00:00',
    endTime: '16:00:00',
    timezone: 'Asia/Kolkata',
  ),
  RefereeAvailabilitySlot(
    id: 3,
    day: 'TUESDAY',
    startTime: '10:00:00',
    endTime: '16:00:00',
    timezone: 'Asia/Kolkata',
    isEnabled: false,
  ),
  RefereeAvailabilitySlot(
    id: 4,
    day: 'THURSDAY',
    startTime: '12:00:00',
    endTime: '18:00:00',
    timezone: 'Asia/Kolkata',
  ),
];

class _FakeWeeklyAvailabilityCubit extends WeeklyAvailabilityCubit {
  _FakeWeeklyAvailabilityCubit()
      : super(remoteDataSource: RefereeRemoteDataSource()) {
    emit(_loadedFixture());
  }

  final List<(String, bool)> dayToggles = [];
  final List<(int, bool)> slotToggles = [];
  int loadCalls = 0;

  static WeeklyAvailabilityLoaded _loadedFixture({bool isSaving = false}) {
    return WeeklyAvailabilityLoaded(
      weekdays: _weekdays,
      slots: _slots,
      timezone: 'Asia/Kolkata',
      days: _days,
      isSaving: isSaving,
    );
  }

  void showLoading() => emit(const WeeklyAvailabilityLoading());
  void showError(String message) => emit(WeeklyAvailabilityError(message));

  @override
  Future<void> load() async {
    loadCalls++;
    emit(_loadedFixture());
  }

  @override
  Future<void> refresh() async => emit(_loadedFixture());

  @override
  Future<String?> toggleDay(String day, {required bool isEnabled}) async {
    dayToggles.add((day, isEnabled));
    return null;
  }

  @override
  Future<String?> toggleSlot(int slotId, {required bool isEnabled}) async {
    slotToggles.add((slotId, isEnabled));
    return null;
  }

  @override
  Future<String?> createSlot({
    required String day,
    required String startTime,
    required String endTime,
  }) async {
    return null;
  }

  @override
  Future<String?> updateSlot({
    required int slotId,
    required String day,
    required String startTime,
    required String endTime,
  }) async {
    return null;
  }

  @override
  Future<String?> deleteSlot(int slotId) async => null;

  @override
  Future<String?> clearDay(String day) async => null;
}

RefereeBankDetails _bank({
  int id = 1,
  String bankName = 'HDFC Bank',
  String holder = 'Rajesh Kumar',
  String masked = '********9012',
  bool isDefault = true,
  String? upiId,
}) {
  return RefereeBankDetails(
    id: id,
    type: 'BANK',
    accountHolderName: holder,
    accountNumber: masked,
    maskedAccountNumber: masked,
    ifscCode: 'HDFC0001234',
    bankName: bankName,
    branchName: 'Gachibowli',
    upiId: upiId,
    summary: 'Bank account ending 9012',
    status: 1,
    statusLabel: 'Active',
    isActive: true,
    verificationStatus: 2,
    verificationStatusLabel: 'Verified',
    isDefault: isDefault,
  );
}

RefereeBankDetails _upi({int id = 2}) {
  return RefereeBankDetails(
    id: id,
    type: 'UPI',
    upiId: 'rahul@okaxis',
    summary: 'ra***@okaxis',
    status: 1,
    statusLabel: 'Active',
    isActive: true,
    verificationStatus: 1,
    verificationStatusLabel: 'Pending',
  );
}

Widget _app(Widget home) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SportoTheme.darkTheme,
    home: home,
  );
}

Widget _availabilityApp(_FakeWeeklyAvailabilityCubit cubit) {
  return _app(
    BlocProvider<WeeklyAvailabilityCubit>.value(
      value: cubit,
      child: const ManageAvailabilityScreen(),
    ),
  );
}

void _setSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pump390(WidgetTester tester, Widget home) async {
  _setSize(tester, const Size(390, 844));
  await tester.pumpWidget(_app(home));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _golden(
  WidgetTester tester,
  String name,
  Widget home, {
  Future<void> Function(WidgetTester tester)? afterPump,
}) async {
  await _pump390(tester, home);
  if (afterPump != null) await afterPump(tester);
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

Future<void> _fillBankForm(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const ValueKey('bank_field_bank_name')),
    'HDFC Bank',
  );
  await tester.enterText(
    find.byKey(const ValueKey('bank_field_branch_name')),
    'Gachibowli',
  );
  await tester.enterText(
    find.byKey(const ValueKey('bank_field_ifsc')),
    'HDFC0001234',
  );
  await tester.enterText(
    find.byKey(const ValueKey('bank_field_holder_name')),
    'Rajesh Kumar',
  );
  await tester.enterText(
    find.byKey(const ValueKey('bank_field_account_number')),
    '50100123454521',
  );
}

/// Mirrors the live GET /v1/referee/notification-preferences payload.
List<RefereeNotificationCategory> _notificationCategories() => const [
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

Widget _notificationSettings() {
  return NotificationSettingsScreen(
    loader: () async => _notificationCategories(),
    saver: (_, __) async {},
  );
}

Widget _notificationCategory(String apiId) {
  final category = _notificationCategories().firstWhere((c) => c.id == apiId);
  return NotificationCategoryScreen(
    apiId: apiId,
    title: category.title,
    description: category.description,
    initialEnabled: category.isEnabled,
    saver: (_, __) async {},
  );
}

void main() {
  group('Figma goldens at 390x844', () {
    testWidgets('114 bank onboarding', (tester) async {
      await _golden(tester, '114_onboarding_390', const BankOnboardingScreen());
      expect(find.text('Back Account'), findsOneWidget);
    });

    testWidgets('115 add bank account', (tester) async {
      await _golden(
        tester,
        '115_bank_add_390',
        const AddBankAccountScreen(),
      );
      expect(find.text('Save Bank'), findsOneWidget);
    });

    testWidgets('116 bank accounts list', (tester) async {
      await _golden(
        tester,
        '116_bank_list_390',
        BankAccountsScreen(
          accountsFuture: Future.value([
            _bank(id: 1, isDefault: true),
            _upi(),
          ]),
        ),
      );
      expect(find.text('2 Banks Accounts'), findsOneWidget);
    });

    testWidgets('117 bank account details', (tester) async {
      await _golden(
        tester,
        '117_bank_details_390',
        BankAccountDetailsScreen(
          details: _bank(upiId: 'turfenergy@okhdfcbank'),
        ),
      );
      expect(find.text('XXXX XXXX 9012'), findsOneWidget);
    });

    testWidgets('119 availability daily', (tester) async {
      await _golden(
        tester,
        '119_availability_390',
        BlocProvider<WeeklyAvailabilityCubit>.value(
          value: _FakeWeeklyAvailabilityCubit(),
          child: const ManageAvailabilityScreen(),
        ),
      );
      expect(find.text('Manage Availability'), findsOneWidget);
    });

    testWidgets('120 availability hourly', (tester) async {
      await _golden(
        tester,
        '120_availability_hourly_390',
        BlocProvider<WeeklyAvailabilityCubit>.value(
          value: _FakeWeeklyAvailabilityCubit(),
          child: const ManageAvailabilityScreen(),
        ),
        afterPump: (tester) async {
          await tester.tap(find.text('Hourly'));
          await tester.pumpAndSettle();
        },
      );
      expect(find.text('Slots'), findsOneWidget);
    });

    testWidgets('121 add slot sheet', (tester) async {
      await _golden(
        tester,
        '121_add_slot_sheet_390',
        BlocProvider<WeeklyAvailabilityCubit>.value(
          value: _FakeWeeklyAvailabilityCubit(),
          child: const ManageAvailabilityScreen(),
        ),
        afterPump: (tester) async {
          await tester.tap(find.text('Hourly'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(const ValueKey<String>('availability_add_slot')),
          );
          await tester.pumpAndSettle();
        },
      );
      expect(
        find.byKey(const ValueKey<String>('add_slot_sheet')),
        findsOneWidget,
      );
    });

    testWidgets('123 notification settings', (tester) async {
      await _golden(
        tester,
        '123_notifications_390',
        _notificationSettings(),
      );
      expect(find.text('Notification Settings'), findsOneWidget);
    });

    testWidgets('124 notification category', (tester) async {
      await _golden(
        tester,
        '124_notification_category_390',
        _notificationCategory('match'),
      );
      expect(find.text('Matches'), findsWidgets);
    });
  });

  group('Bank Figma geometry and states', () {
    testWidgets('114 onboarding CTA is 44px safe and fits 360x800',
        (tester) async {
      _setSize(tester, const Size(360, 800));
      await tester.pumpWidget(_app(const BankOnboardingScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final Finder addButton = find.ancestor(
        of: find.text('Add Bank'),
        matching: find.byType(InkWell),
      );
      expect(addButton, findsWidgets);
      final Size size = tester.getSize(addButton.first);
      expect(size.height, greaterThanOrEqualTo(44));
      expect(size.width, lessThanOrEqualTo(360));
    });

    testWidgets('115 add form disables fields and button while saving',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      final completer = Completer<RefereeBankDetails>();
      await tester.pumpWidget(
        _app(
          AddBankAccountScreen(
            submit: (request, {existing}) => completer.future,
          ),
        ),
      );
      await _fillBankForm(tester);
      await tester.ensureVisible(find.text('Save Bank'));
      await tester.tap(find.text('Save Bank'));
      await tester.pump();

      expect(find.text('Saving…'), findsOneWidget);
      final TextFormField bankName = tester.widget<TextFormField>(
        find.byKey(const ValueKey('bank_field_bank_name')),
      );
      expect(bankName.enabled, isFalse);

      completer.complete(_bank());
      await tester.pumpAndSettle();
      expect(find.text('Bank account added. Verification is pending.'),
          findsOneWidget);
    });

    testWidgets('115 add form fits 360x800', (tester) async {
      _setSize(tester, const Size(360, 800));
      await tester.pumpWidget(_app(const AddBankAccountScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(const ValueKey('bank_back_button'))),
        const Size(44, 44),
      );
    });

    testWidgets('116 list loading skeleton, empty and error+retry',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      final completer = Completer<List<RefereeBankDetails>>();
      await tester.pumpWidget(
        _app(BankAccountsScreen(accountsFuture: completer.future)),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey<String>('bank_accounts_loading')),
        findsOneWidget,
      );
      expect(find.byType(SportoShimmer), findsAtLeastNWidgets(4));

      completer.complete(const []);
      await tester.pumpAndSettle();
      expect(find.text('No Bank Account'), findsOneWidget);
      expect(tester.takeException(), isNull);

      var attempts = 0;
      Future<List<RefereeBankDetails>> load() async {
        attempts++;
        if (attempts == 1) throw const SportoApiException('offline');
        return [_bank()];
      }

      await tester.pumpWidget(
        _app(
          BankAccountsScreen(
            key: const ValueKey<String>('bank_list_error'),
            loadAccounts: load,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text("Couldn't load bank accounts."), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('HDFC Bank'), findsOneWidget);
    });

    testWidgets('116 list fits 360x800 and keeps 44px targets', (tester) async {
      _setSize(tester, const Size(360, 800));
      await tester.pumpWidget(
        _app(
          BankAccountsScreen(
            accountsFuture: Future.value([_bank(), _upi()]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(const ValueKey('bank_back_button'))),
        const Size(44, 44),
      );
    });

    testWidgets('117 details shows honest missing UPI and 44px actions',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_app(BankAccountDetailsScreen(details: _bank())));
      await tester.pumpAndSettle();

      expect(find.text('—'), findsOneWidget);
      expect(find.text('50100234589012'), findsNothing);
      expect(
        tester.getSize(find.byKey(const ValueKey('bank_eye_toggle'))),
        const Size(44, 44),
      );
      for (final label in const [
        'Add Bank Account',
        'Change Bank Account',
        'Re-verify Bank Account',
      ]) {
        final Size size = tester.getSize(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(InkWell),
              )
              .first,
        );
        expect(size.height, greaterThanOrEqualTo(44), reason: label);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('117 details fits 360x800', (tester) async {
      _setSize(tester, const Size(360, 800));
      await tester.pumpWidget(_app(BankAccountDetailsScreen(details: _bank())));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Availability Figma geometry and states', () {
    testWidgets('119 daily cards use 59px height and 44px targets',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      final cubit = _FakeWeeklyAvailabilityCubit();
      await tester.pumpWidget(_availabilityApp(cubit));
      await tester.pumpAndSettle();

      final Size monday = tester.getSize(
        find.byKey(const ValueKey<String>('availability_day_MONDAY')),
      );
      expect(monday.width, 350);
      expect(monday.height, 59);
      expect(
        tester.getSize(find.byKey(const ValueKey('manage_availability_back'))),
        const Size(44, 44),
      );
      expect(
        tester.getSize(
          find.byKey(const ValueKey('availability_day_switch_MONDAY')),
        ),
        const Size(44, 44),
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('availability_day_MONDAY')),
      );
      await tester.pump();
      expect(cubit.dayToggles, contains(('MONDAY', false)));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '120 hourly Add Slot button is 44px high and sheet is 214px wide',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      final cubit = _FakeWeeklyAvailabilityCubit();
      await tester.pumpWidget(_availabilityApp(cubit));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hourly'));
      await tester.pumpAndSettle();

      expect(
        tester
            .getSize(
              find.byKey(const ValueKey<String>('availability_add_slot')),
            )
            .height,
        greaterThanOrEqualTo(44),
      );
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.byKey(const ValueKey<String>('availability_add_slot')),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(
          find.byKey(const ValueKey<String>('add_slot_submit')),
        ),
        const Size(214, 48),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('availability fits 360x800 in daily, hourly and sheet',
        (tester) async {
      _setSize(tester, const Size(360, 800));
      final cubit = _FakeWeeklyAvailabilityCubit();
      await tester.pumpWidget(_availabilityApp(cubit));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Hourly'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.byKey(const ValueKey<String>('availability_add_slot')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('availability loading, error+retry and empty day states',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      final cubit = _FakeWeeklyAvailabilityCubit();
      await tester.pumpWidget(_availabilityApp(cubit));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hourly'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sun'));
      await tester.pumpAndSettle();
      expect(find.text('No slots for Sunday'), findsOneWidget);

      cubit.showLoading();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(SportoShimmer), findsAtLeastNWidgets(6));

      cubit.showError('Backend is down');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('Unable to load availability'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(cubit.loadCalls, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('Notification Figma geometry and states', () {
    testWidgets('123 list cards use Figma 10px radius and dark surface',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_app(_notificationSettings()));
      await tester.pumpAndSettle();

      final Finder row = find.byKey(
        const ValueKey<String>('notification_row_match'),
      );
      final Material material = tester.widget<Material>(
        find.descendant(of: row, matching: find.byType(Material)).first,
      );
      expect(material.color, const Color(0xFF17191E));
      expect(material.borderRadius, BorderRadius.circular(10));
      expect(tester.getSize(row).height, greaterThanOrEqualTo(44));
      expect(
        tester.getSize(
          find.byKey(const ValueKey<String>('notification_back_button')),
        ),
        const Size(44, 44),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('124 category master switch saves through the saver seam',
        (tester) async {
      _setSize(tester, const Size(360, 800));
      final saves = <(String, bool)>[];
      final category =
          _notificationCategories().firstWhere((c) => c.id == 'tournament');
      await tester.pumpWidget(
        _app(
          NotificationCategoryScreen(
            apiId: 'tournament',
            title: category.title,
            description: category.description,
            initialEnabled: false,
            saver: (id, enabled) async {
              saves.add((id, enabled));
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.byKey(
          const ValueKey<String>('notification_toggle_tournament'),
        ),
      );
      await tester.pumpAndSettle();

      final Semantics toggled = tester.widget<Semantics>(
        find.byKey(
          const ValueKey<String>('notification_toggle_tournament'),
        ),
      );
      expect(toggled.properties.toggled, isTrue);
      expect(saves, [('tournament', true)]);
      expect(
        tester
            .getSize(
              find.byKey(
                const ValueKey<String>(
                  'notification_pref_row_tournament',
                ),
              ),
            )
            .height,
        greaterThanOrEqualTo(44),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('notifications fit 360x800 for every category', (tester) async {
      _setSize(tester, const Size(360, 800));
      await tester.pumpWidget(_app(_notificationSettings()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final category in _notificationCategories()) {
        await tester.pumpWidget(_app(_notificationCategory(category.id!)));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: category.id,
        );
      }
    });
  });
}
