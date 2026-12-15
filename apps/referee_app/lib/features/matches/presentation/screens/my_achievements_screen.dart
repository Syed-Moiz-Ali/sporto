import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../widgets/profile/profile_widgets.dart';

/// Figma 98/99 - My Achievements chrome.
///
/// The backend does not expose an achievements/badges endpoint or model yet,
/// so the screen renders a real unavailable state (header + honest copy) and
/// never fabricates badge rows, counts, or locked placeholder badges.
class MyAchievementsScreen extends StatelessWidget {
  const MyAchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final tokens = context.sporto;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: tokens.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const ProfilePageHeader(title: 'My Achievements'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20 * scale,
                  10 * scale,
                  20 * scale,
                  24 * scale + bottomInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      label: 'Achievement badge data is not available yet',
                      child: Text(
                        'Badge data is not available yet',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w500,
                          color: tokens.muted,
                          height: 1.3,
                        ),
                      ),
                    ),
                    SizedBox(height: 16 * scale),
                    const ProfileStatePanel(
                      key: ValueKey('achievements_empty_state'),
                      icon: Icons.military_tech_outlined,
                      title: 'No achievements to display',
                      message:
                          'Achievement badges are not provided by the server '
                          'yet. Your earned badges will appear here once that '
                          'data is available.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
