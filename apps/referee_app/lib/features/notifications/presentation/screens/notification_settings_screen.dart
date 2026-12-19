import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../core/di/dependency_injector.dart';
import '../notification_icons.dart';
import '../notification_models.dart';
import '../notification_shared.dart';
import 'notification_category_screen.dart';

/// Notification settings landing page (Figma screen 01), backed by the
/// live notification-preferences API (`GET /v1/referee/notification-preferences`):
/// rows are the server categories with their real titles/descriptions.
/// [loader]/[saver] are test seams defaulting to the DI remote datasource.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key, this.loader, this.saver});

  final NotificationPreferencesLoader? loader;
  final NotificationPreferenceSaver? saver;

  static const String subtitle = 'Choose what you want to be notified about.';

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  List<RefereeNotificationCategory>? _categories;
  bool _loading = true;
  bool _loadFailed = false;

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final loader = widget.loader;
      final categories = loader != null
          ? await loader()
          : (await _remote.getNotificationPreferencesData()).categories;
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  /// Optimistic single-category update; rethrows on failure so the
  /// category screen can surface the error (state reverts here too).
  Future<void> _applyToggle(String id, bool enabled) async {
    final categories = _categories;
    if (categories == null) return;
    final index = categories.indexWhere((c) => c.id == id);
    if (index < 0) return;
    final previous = categories[index];
    setState(() {
      _categories = List.of(categories)
        ..[index] = previous.copyWith(isEnabled: enabled);
    });
    try {
      final saver = widget.saver;
      if (saver != null) {
        await saver(id, enabled);
      } else {
        await _remote.updateNotificationPreference(id: id, isEnabled: enabled);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          final current = _categories;
          if (current != null && index < current.length) {
            _categories = List.of(current)..[index] = previous;
          }
        });
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double scale = context.sportoScale;
    final categories = _categories;

    return Scaffold(
      backgroundColor: NotificationPalette.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NotificationPageHeader(
              title: 'Notification Settings',
              scale: scale,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20 * scale,
                  10 * scale,
                  20 * scale,
                  20 * scale,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      NotificationSettingsScreen.subtitle,
                      style: SportoTextStyles.text(
                        size: 14 * scale,
                        weight: FontWeight.w500,
                        color: NotificationPalette.muted,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 10 * scale),
                    if (_loading)
                      Padding(
                        padding: EdgeInsets.only(top: 48 * scale),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFF4B41A),
                          ),
                        ),
                      )
                    else if (_loadFailed)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Could not load notification settings.',
                            style: SportoTextStyles.text(
                              size: 14 * scale,
                              weight: FontWeight.w500,
                              color: NotificationPalette.muted,
                              height: 1.3,
                            ),
                          ),
                          SizedBox(height: 12 * scale),
                          TextButton(
                            onPressed: _load,
                            style: TextButton.styleFrom(
                              minimumSize: Size(44 * scale, 44 * scale),
                            ),
                            child: Text(
                              'Retry',
                              style: SportoTextStyles.text(
                                size: 14 * scale,
                                weight: FontWeight.w600,
                                color: Color(0xFFF4B41A),
                              ),
                            ),
                          ),
                        ],
                      )
                    else if (categories == null || categories.isEmpty)
                      Text(
                        'No notification settings available.',
                        style: SportoTextStyles.text(
                          size: 14 * scale,
                          weight: FontWeight.w500,
                          color: NotificationPalette.muted,
                          height: 1.3,
                        ),
                      )
                    else
                      for (var i = 0; i < categories.length; i++) ...[
                        if (i > 0) SizedBox(height: 6 * scale),
                        _CategoryRow(
                          category: categories[i],
                          scale: scale,
                          onOpen: () => _open(categories[i]),
                        ),
                      ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(RefereeNotificationCategory category) {
    final presentation = notificationCategoryForApiId(category.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationCategoryScreen(
          category: presentation,
          apiId: category.id,
          title: category.title?.trim().isNotEmpty == true
              ? category.title
              : presentation?.title,
          description: category.description?.trim().isNotEmpty == true
              ? category.description
              : presentation?.summary,
          initialEnabled: category.isEnabled,
          saver: _applyToggle,
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.scale,
    required this.onOpen,
  });

  final RefereeNotificationCategory category;
  final double scale;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final presentation = notificationCategoryForApiId(category.id);
    final title = category.title?.trim().isNotEmpty == true
        ? category.title!.trim()
        : (presentation?.title ?? 'Notifications');
    final summary = category.description?.trim().isNotEmpty == true
        ? category.description!.trim()
        : (presentation?.summary ?? '');
    final iconAsset = presentation?.iconAsset ?? NotificationIcons.bell;
    return Semantics(
      key: ValueKey<String>('notification_row_${category.id}'),
      container: true,
      button: true,
      label: summary.isEmpty ? title : '$title. $summary',
      excludeSemantics: true,
      onTap: onOpen,
      child: NotificationCard(
        scale: scale,
        minHeight: 48,
        onTap: onOpen,
        child: Row(
          children: [
            Container(
              width: 40 * scale,
              height: 40 * scale,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: NotificationPalette.iconTile,
                borderRadius: BorderRadius.circular(14 * scale),
              ),
              child: SportoSvgIcon(
                iconAsset,
                width: 24 * scale,
                height: 24 * scale,
              ),
            ),
            SizedBox(width: 8 * scale),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SportoTextStyles.text(
                      size: 14 * scale,
                      weight: FontWeight.w500,
                      color: NotificationPalette.white,
                      height: 1.3,
                    ),
                  ),
                  if (summary.isNotEmpty) ...[
                    SizedBox(height: 4 * scale),
                    Text(
                      summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SportoTextStyles.text(
                        size: 10 * scale,
                        weight: FontWeight.w400,
                        color: NotificationPalette.muted,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 10 * scale),
            SportoSvgIcon(
              NotificationIcons.chevronRight,
              width: 16 * scale,
              height: 16 * scale,
            ),
          ],
        ),
      ),
    );
  }
}
