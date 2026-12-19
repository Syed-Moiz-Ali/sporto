import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/core/session/referee_session_cleanup.dart';

void main() {
  test('session cleanup runs (preferences are server-backed)', () {
    // Notification preferences now live on the server
    // (/v1/referee/notification-preferences); there is no per-referee
    // local store to leak across sessions. The hook must simply not
    // throw and stay safe to call on logout/session expiry.
    expect(clearRefereeUserState, returnsNormally);
  });
}
