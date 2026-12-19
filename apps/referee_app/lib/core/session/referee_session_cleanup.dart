/// Clears per-referee in-memory state that must not leak into the next
/// session on a shared device.
///
/// Notification preferences are server-backed
/// (`/v1/referee/notification-preferences`) and bank accounts are loaded
/// from the API per session, so neither keeps local state to clear.
/// Kept as the single session-teardown hook for future local stores.
void clearRefereeUserState() {}
