import '../../features/notifications/presentation/notification_store.dart';

/// Clears per-referee in-memory state that must not leak into the next session
/// on a shared device.
///
/// Bank accounts are loaded from the API per session and are not kept in a
/// local store, so there is no bank state to clear here.
void clearRefereeUserState() {
  NotificationPreferencesStore.instance.clearForSession();
}
