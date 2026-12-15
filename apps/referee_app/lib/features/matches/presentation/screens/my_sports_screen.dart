import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../core/di/dependency_injector.dart';
import '../widgets/profile/profile_widgets.dart';

/// Figma 133/134 - My Sports.
///
/// Reads the real sports list from the existing referee profile response
/// (`getProfile().sports`). The application endpoint only returns sport IDs,
/// so profile names are the honest source and no add-sport catalogue is
/// fabricated. Empty profile sports renders an honest empty state.
class MySportsScreen extends StatefulWidget {
  const MySportsScreen({
    super.key,
    this.loadProfile,
    this.initialProfile,
  });

  /// Test/preview override so widget tests never touch the live network.
  final Future<RefereeProfileResponse> Function()? loadProfile;

  /// Optional profile already loaded by [RefereeProfileScreen].
  final RefereeProfileResponse? initialProfile;

  @override
  State<MySportsScreen> createState() => _MySportsScreenState();
}

class _MySportsScreenState extends State<MySportsScreen> {
  late Future<RefereeProfileResponse> _profile;

  @override
  void initState() {
    super.initState();
    _profile = _loadProfile();
  }

  Future<RefereeProfileResponse> _loadProfile() {
    final initial = widget.initialProfile;
    if (initial != null) return Future.value(initial);
    final loader = widget.loadProfile;
    if (loader != null) return loader();
    return DependencyInjector.instance.refereeRemoteDataSource.getProfile();
  }

  void _retry() {
    final next = _loadProfile();
    setState(() {
      _profile = next;
    });
  }

  void _showUnavailable(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: context.sporto.cardElevated,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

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
            ProfilePageHeader(
              title: 'My Sports',
              trailing: _NewSportButton(
                scale: scale,
                onTap: () =>
                    _showUnavailable('Adding sports is not available yet.'),
              ),
            ),
            Expanded(
              child: FutureBuilder<RefereeProfileResponse>(
                future: _profile,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting ||
                      snapshot.connectionState == ConnectionState.none) {
                    return _SportsSkeleton(scale: scale);
                  }
                  if (snapshot.hasError || !snapshot.hasData) {
                    return ProfileStatePanel(
                      icon: Icons.cloud_off_rounded,
                      title: 'Unable to load sports',
                      message: 'Check your connection and try again.',
                      actionLabel: 'Retry',
                      onAction: _retry,
                      cardStyle: false,
                    );
                  }
                  final profile = snapshot.data!;
                  final sports = profile.sports
                      .map((sport) => sport.trim())
                      .where((sport) => sport.isNotEmpty)
                      .toList(growable: false);
                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      20 * scale,
                      10 * scale,
                      20 * scale,
                      24 * scale + bottomInset,
                    ),
                    children: [
                      Text(
                        'Choose the sports you play so we can find relevant '
                        'tournaments, teams and players for you.',
                        style: TextStyle(
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w500,
                          color: tokens.muted,
                          height: 1.45,
                        ),
                      ),
                      SizedBox(height: 10 * scale),
                      Text(
                        'You can change these anytime.',
                        style: TextStyle(
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w500,
                          color: tokens.accentGreen,
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: 24 * scale),
                      Text(
                        'Your Sports',
                        style: TextStyle(
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w500,
                          color: tokens.muted,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 12 * scale),
                      if (sports.isEmpty)
                        const ProfileStatePanel(
                          key: ValueKey('sports_empty_state'),
                          icon: Icons.sports_outlined,
                          title: 'No sports added yet',
                          message: 'Sports linked to your referee profile will '
                              'appear here once they are available.',
                        )
                      else
                        for (var i = 0; i < sports.length; i++) ...[
                          _SportCard(
                            name: sports[i],
                            scale: scale,
                            onChange: () => _showUnavailable(
                              'Sport changes are not available yet.',
                            ),
                          ),
                          if (i != sports.length - 1)
                            SizedBox(height: 10 * scale),
                        ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewSportButton extends StatelessWidget {
  final double scale;
  final VoidCallback onTap;

  const _NewSportButton({required this.scale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Semantics(
      button: true,
      label: 'New Sport',
      child: SizedBox(
        height: 44 * scale,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey('sports_new_button'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(10 * scale),
            child: Center(
              child: Container(
                height: 27 * scale,
                padding: EdgeInsets.symmetric(horizontal: 10 * scale),
                decoration: BoxDecoration(
                  gradient: tokens.gradientBlue,
                  borderRadius: BorderRadius.circular(10 * scale),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_rounded,
                      size: 12 * scale,
                      color: const Color(0xFF090C10),
                    ),
                    SizedBox(width: 4 * scale),
                    Text(
                      'New Sport',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF090C10),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SportCard extends StatelessWidget {
  final String name;
  final double scale;
  final VoidCallback onChange;

  const _SportCard({
    required this.name,
    required this.scale,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 80 * scale),
      padding: EdgeInsets.all(12 * scale),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF173824), Color(0xB30E2418)],
        ),
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(
          color: tokens.accentGreen.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50 * scale,
            height: 50 * scale,
            decoration: BoxDecoration(
              color: tokens.card.withValues(alpha: 0.40),
              borderRadius: BorderRadius.circular(14 * scale),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.sports_cricket_rounded,
              size: 26 * scale,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            child: Text(
              name,
              softWrap: true,
              style: TextStyle(
                fontSize: 16 * scale,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.25,
              ),
            ),
          ),
          SizedBox(width: 8 * scale),
          Semantics(
            button: true,
            label: 'Change $name',
            child: SizedBox(
              height: 44 * scale,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: ValueKey('sports_change_$name'),
                  onTap: onChange,
                  borderRadius: BorderRadius.circular(10 * scale),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4 * scale),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Change',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 10 * scale,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF7AD3FF),
                            height: 1.2,
                          ),
                        ),
                        SizedBox(width: 2 * scale),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 14,
                          color: Color(0xFF7AD3FF),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SportsSkeleton extends StatelessWidget {
  final double scale;

  const _SportsSkeleton({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading sports',
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20 * scale,
          10 * scale,
          20 * scale,
          24 * scale,
        ),
        children: [
          const SkeletonLine(width: 300, height: 14),
          SizedBox(height: 10 * scale),
          const SkeletonLine(width: 130, height: 14),
          SizedBox(height: 24 * scale),
          const SkeletonLine(width: 90, height: 12),
          SizedBox(height: 12 * scale),
          SportoSkeletonCard(height: 80 * scale, borderRadius: 20 * scale),
          SizedBox(height: 10 * scale),
          SportoSkeletonCard(height: 80 * scale, borderRadius: 20 * scale),
        ],
      ),
    );
  }
}
