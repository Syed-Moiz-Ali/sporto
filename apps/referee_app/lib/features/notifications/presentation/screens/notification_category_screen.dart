import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../core/di/dependency_injector.dart';
import '../notification_models.dart';
import '../notification_shared.dart';

/// Persists one master category switch; throws on failure.
typedef NotificationPreferenceSaver = Future<void> Function(
  String id,
  bool enabled,
);

/// Loads the server preference categories.
typedef NotificationPreferencesLoader
    = Future<List<RefereeNotificationCategory>> Function();

/// Category detail page (Figma screens 02-06), backed by the live
/// notification-preferences API: one master switch per category
/// (`PUT /v1/referee/notification-preferences`). The API has no
/// sub-preferences, so the Figma sub-toggle rows are replaced by the
/// single server-backed switch with the category description.
///
/// Values can be passed in from the settings list ([apiId], [title],
/// [description], [initialEnabled], [saver]); when they are missing
/// (router deep link with only [category]) the screen loads them itself.
class NotificationCategoryScreen extends StatefulWidget {
  const NotificationCategoryScreen({
    super.key,
    this.category,
    this.apiId,
    this.title,
    this.description,
    this.initialEnabled,
    this.saver,
    this.loader,
  });

  /// Presentation category (icon/title fallback), used by the router.
  final NotificationCategory? category;

  /// Server category id (`match`, `payments`, ...). Derived from
  /// [category] when omitted.
  final String? apiId;
  final String? title;
  final String? description;
  final bool? initialEnabled;

  /// Test/settings seam; defaults to the DI remote datasource.
  final NotificationPreferenceSaver? saver;

  /// Test seam; defaults to the DI remote datasource.
  final NotificationPreferencesLoader? loader;

  @override
  State<NotificationCategoryScreen> createState() =>
      _NotificationCategoryScreenState();
}

class _NotificationCategoryScreenState
    extends State<NotificationCategoryScreen> {
  String? _title;
  String? _description;
  bool _enabled = false;
  bool _loading = true;
  bool _saving = false;
  bool _loadFailed = false;

  String get _apiId =>
      widget.apiId ??
      (widget.category == null
          ? 'match'
          : notificationApiIdFor(widget.category!));

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  @override
  void initState() {
    super.initState();
    _title = widget.title;
    _description = widget.description;
    final initial = widget.initialEnabled;
    if (initial != null && widget.title != null) {
      _enabled = initial;
      _loading = false;
    } else {
      _load();
    }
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
      final match = categories.where((c) => c.id == _apiId).firstOrNull;
      if (!mounted) return;
      setState(() {
        if (match == null) {
          _loadFailed = true;
        } else {
          _title = match.title ?? _title;
          _description = match.description ?? _description;
          _enabled = match.isEnabled;
        }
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

  Future<void> _toggle(bool value) async {
    if (_saving) return;
    final previous = _enabled;
    setState(() {
      _enabled = value;
      _saving = true;
    });
    try {
      final saver = widget.saver;
      if (saver != null) {
        await saver(_apiId, value);
      } else {
        await _remote.updateNotificationPreference(
            id: _apiId, isEnabled: value);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _enabled = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not update setting. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _pop() {
    final NavigatorState navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double scale = context.sportoScale;
    final title = _title ?? widget.category?.title ?? 'Notifications';
    final description =
        _description ?? 'Choose what you want to be notified about.';

    return Scaffold(
      backgroundColor: NotificationPalette.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NotificationPageHeader(
              title: title,
              scale: scale,
              onBack: _pop,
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
                child: _loading
                    ? Padding(
                        padding: EdgeInsets.only(top: 48 * scale),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFF4B41A),
                          ),
                        ),
                      )
                    : _loadFailed
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Could not load this setting.',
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
                        : NotificationCard(
                            key: ValueKey<String>(
                              'notification_pref_row_$_apiId',
                            ),
                            scale: scale,
                            minHeight: 57,
                            onTap: _saving ? null : () => _toggle(!_enabled),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                      SizedBox(height: 4 * scale),
                                      Text(
                                        description,
                                        style: SportoTextStyles.text(
                                          size: 12 * scale,
                                          weight: FontWeight.w400,
                                          color: NotificationPalette.muted,
                                          height: 1.25,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8 * scale),
                                NotificationToggle(
                                  toggleKey: ValueKey<String>(
                                    'notification_toggle_$_apiId',
                                  ),
                                  value: _enabled,
                                  semanticLabel: title,
                                  scale: scale,
                                  onChanged: _saving ? (_) {} : _toggle,
                                ),
                              ],
                            ),
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
