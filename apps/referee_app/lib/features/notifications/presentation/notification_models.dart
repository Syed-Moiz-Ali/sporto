import 'notification_icons.dart';

/// The five notification groups shown on the settings list screen.
///
/// These are presentation metadata only (icon/title fallbacks). The
/// actual preference state lives on the server
/// (`GET/PUT /v1/referee/notification-preferences`) as one master
/// switch per category — there is no sub-preference granularity.
enum NotificationCategory {
  match(
    id: 'match',
    title: 'Match Notifications',
    summary: 'Captain, Batter, Bowler',
    iconAsset: NotificationIcons.bell,
  ),
  tournament(
    id: 'tournament',
    title: 'Tournament Updates',
    summary: 'Schedules, rounds & announcements',
    iconAsset: NotificationIcons.trophy,
  ),
  team(
    id: 'team',
    title: 'Team & Requests',
    summary: 'Invites, join requests & updates',
    iconAsset: NotificationIcons.users,
  ),
  registration(
    id: 'registration',
    title: 'Registration & Payments',
    summary: 'Registration & payment updates',
    iconAsset: NotificationIcons.card,
  ),
  others(
    id: 'others',
    title: 'Others',
    summary: 'Nearby tournaments & offers',
    iconAsset: NotificationIcons.megaphone,
  );

  const NotificationCategory({
    required this.id,
    required this.title,
    required this.summary,
    required this.iconAsset,
  });

  final String id;
  final String title;

  /// Short secondary line shown in the settings list row.
  final String summary;

  /// SVG registered under `packages/ui_kit/assets/notifications/icons/`.
  final String iconAsset;
}

/// Maps a server category id to its presentation category, if any.
/// The server calls the payments group `payments`; the UI enum calls
/// it `registration`.
NotificationCategory? notificationCategoryForApiId(String? id) => switch (id) {
      'match' => NotificationCategory.match,
      'tournament' => NotificationCategory.tournament,
      'team' => NotificationCategory.team,
      'payments' => NotificationCategory.registration,
      'others' => NotificationCategory.others,
      _ => null,
    };

/// Server category id for [category] (`registration` -> `payments`).
String notificationApiIdFor(NotificationCategory category) =>
    category == NotificationCategory.registration ? 'payments' : category.id;
