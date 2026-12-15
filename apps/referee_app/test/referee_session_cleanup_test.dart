import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/core/session/referee_session_cleanup.dart';
import 'package:referee_app/features/notifications/presentation/notification_models.dart';
import 'package:referee_app/features/notifications/presentation/notification_store.dart';

void main() {
  test('logout clears per-referee notification state', () {
    final category = NotificationCategory.match;
    NotificationPreferencesStore.instance.update(
      category,
      NotificationPreferences.defaultsFor(category).toggled(
        'match_reminders',
      ),
    );

    clearRefereeUserState();

    expect(
      NotificationPreferencesStore.instance
          .preferencesFor(category)
          .isEnabled('match_reminders'),
      isFalse,
    );
  });
}
