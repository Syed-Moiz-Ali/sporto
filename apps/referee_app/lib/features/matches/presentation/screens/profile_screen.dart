import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:core/core.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../../../../core/session/referee_session_cleanup.dart';
import '../../../wallet/presentation/wallet_formatters.dart';
import '../widgets/profile/profile_widgets.dart';

/// Figma 91/95 - Referee profile hub.
///
/// Uses the existing live `getProfile()` wiring and real profile/statistics
/// fields only. Destinations that already have an [AppRouter] route keep the
/// existing `context.push` behavior; My Achievements and My Sports open their
/// new screens (routes `/my-achievements` and `/my-sports` are reported for
/// the router owner to add) or invoke optional callbacks.
class RefereeProfileScreen extends StatefulWidget {
  const RefereeProfileScreen({
    super.key,
    this.loadProfile,
    this.onOpenAchievements,
    this.onOpenSports,
    this.onOpenBookingHistory,
  });

  /// Test/preview override so widget tests never touch the live network.
  final Future<RefereeProfileResponse> Function()? loadProfile;

  /// Optional navigation hooks for destinations without dedicated routes yet.
  final VoidCallback? onOpenAchievements;
  final VoidCallback? onOpenSports;
  final VoidCallback? onOpenBookingHistory;

  @override
  State<RefereeProfileScreen> createState() => _RefereeProfileScreenState();
}

class _RefereeProfileScreenState extends State<RefereeProfileScreen> {
  static const _canvas = Color(0xFF090C10);
  static const _headerSurface = Color(0xFF0A0E12);

  late Future<RefereeProfileResponse> _profile;

  @override
  void initState() {
    super.initState();
    _profile = _loadProfile();
  }

  Future<RefereeProfileResponse> _loadProfile() {
    final loader = widget.loadProfile;
    if (loader != null) return loader();
    return DependencyInjector.instance.refereeRemoteDataSource.getProfile();
  }

  void _reload() {
    final next = _loadProfile();
    setState(() {
      _profile = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return ColoredBox(
      color: _canvas,
      child: FutureBuilder<RefereeProfileResponse>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting ||
              snapshot.connectionState == ConnectionState.none) {
            return _ProfileSkeleton(scale: scale);
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return SafeArea(
              bottom: false,
              child: ProfileStatePanel(
                icon: Icons.person_off_outlined,
                title: 'Unable to load profile.',
                message: 'Check your connection and try again.',
                actionLabel: 'Retry',
                onAction: _reload,
                cardStyle: false,
              ),
            );
          }
          final profile = snapshot.data!;
          return _buildProfile(context, profile, scale);
        },
      ),
    );
  }

  Widget _buildProfile(
    BuildContext context,
    RefereeProfileResponse profile,
    double scale,
  ) {
    final tokens = context.sporto;
    final name = profile.name.trim().isEmpty ? 'Referee' : profile.name.trim();
    final phone = profile.mobile?.trim();
    final email = profile.email?.trim();
    final secondary = (phone != null && phone.isNotEmpty)
        ? phone
        : ((email != null && email.isNotEmpty) ? email : null);
    final sport = profile.sports.isNotEmpty ? profile.sports.first : null;
    final matches = profile.totalMatches?.toString() ?? '—';
    final rating =
        profile.rating != null ? profile.rating!.toStringAsFixed(1) : '—';
    final disputes = profile.disputesCount?.toString() ?? '—';
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final highlightedItems = <_ProfileMenuItem>[
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Statistic'),
        icon: Icons.insights_rounded,
        label: 'Statistic',
        emphasized: true,
        onTap: () => _showUnavailable('Statistics are not available yet.'),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Wallet & Transactions'),
        icon: Icons.account_balance_wallet_rounded,
        label: 'Wallet & Transactions',
        emphasized: true,
        onTap: () => context.push(AppRouter.walletRoute),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_My Achievements'),
        icon: Icons.military_tech_rounded,
        label: 'My Achievements',
        emphasized: true,
        onTap: () => _openAchievements(context),
      ),
    ];

    final secondaryItems = <_ProfileMenuItem>[
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_My Pricing'),
        icon: Icons.sell_rounded,
        label: 'My Pricing',
        onTap: () => context.push(AppRouter.myPricingPath),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_My Tournaments'),
        icon: Icons.emoji_events_outlined,
        label: 'My Tournaments',
        onTap: () => context.push(AppRouter.tournamentsHistoryRoute),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_My Sports'),
        icon: Icons.sports_rounded,
        label: 'My Sports',
        onTap: () => _openSports(context),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Manage Availability'),
        icon: Icons.calendar_month_rounded,
        label: 'Manage Availability',
        onTap: () => context.push(AppRouter.availabilityPath),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Booking History'),
        icon: Icons.receipt_long_rounded,
        label: 'Booking History',
        onTap: () => _openBookingHistory(context),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Bank Account'),
        icon: Icons.account_balance_rounded,
        label: 'Bank Account',
        onTap: () => context.push(AppRouter.bankAccountsRoute),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Notification Settings'),
        icon: Icons.notifications_rounded,
        label: 'Notification Settings',
        onTap: () => context.push(AppRouter.notificationSettingsRoute),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Settings'),
        icon: Icons.settings_rounded,
        label: 'Settings',
        onTap: () => _showUnavailable('Settings are not available yet.'),
      ),
    ];

    final infoItems = <_ProfileMenuItem>[
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_About Sporto'),
        icon: Icons.info_outline_rounded,
        label: 'About Sporto',
        onTap: () => _showUnavailable('About Sporto is not available yet.'),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Terms & Condition'),
        icon: Icons.description_outlined,
        label: 'Terms & Condition',
        onTap: () =>
            _showUnavailable('Terms & Condition are not available yet.'),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Privacy Policy'),
        icon: Icons.privacy_tip_outlined,
        label: 'Privacy Policy',
        onTap: () => _showUnavailable('Privacy Policy is not available yet.'),
      ),
      _ProfileMenuItem(
        key: const ValueKey('profile_menu_Help Center'),
        icon: Icons.help_outline_rounded,
        label: 'Help Center',
        onTap: () => _showUnavailable('Help Center is not available yet.'),
      ),
    ];

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.only(bottom: 96 * scale + bottomInset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: _headerSurface,
              padding: EdgeInsets.fromLTRB(
                20 * scale,
                10 * scale,
                20 * scale,
                12 * scale,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileHeaderRow(
                    name: name,
                    secondary: secondary,
                    sport: sport,
                    experienceYears: profile.experienceYears,
                    walletBalance: profile.wallet?.balance,
                    currency: profile.wallet?.currency,
                    onWalletTap: () => context.push(AppRouter.walletRoute),
                    scale: scale,
                  ),
                  SizedBox(height: 12 * scale),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileStatTile(
                          value: matches,
                          label: 'Matches',
                          scale: scale,
                        ),
                      ),
                      SizedBox(width: 10 * scale),
                      Expanded(
                        child: _ProfileStatTile(
                          value: rating,
                          label: 'Rating',
                          scale: scale,
                        ),
                      ),
                      SizedBox(width: 10 * scale),
                      Expanded(
                        child: _ProfileStatTile(
                          value: disputes,
                          label: 'Disputes',
                          scale: scale,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16 * scale),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20 * scale),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < highlightedItems.length; i++) ...[
                    _ProfileMenuRow(
                      item: highlightedItems[i],
                      scale: scale,
                    ),
                    if (i != highlightedItems.length - 1)
                      SizedBox(height: 10 * scale),
                  ],
                  SizedBox(height: 10 * scale),
                  for (var i = 0; i < secondaryItems.length; i++) ...[
                    _ProfileMenuRow(
                      item: secondaryItems[i],
                      scale: scale,
                    ),
                    if (i != secondaryItems.length - 1)
                      SizedBox(height: 10 * scale),
                  ],
                  SizedBox(height: 20 * scale),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 10 * scale),
                    decoration: BoxDecoration(
                      color: tokens.card,
                      borderRadius: BorderRadius.circular(16 * scale),
                    ),
                    child: Column(
                      children: [
                        for (final item in infoItems)
                          _ProfileMenuRow(
                            item: item,
                            scale: scale,
                            subdued: true,
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20 * scale),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileBottomAction(
                          key: const ValueKey('profile_action_Support Center'),
                          icon: Icons.support_agent_rounded,
                          label: 'Support Center',
                          scale: scale,
                          onTap: () => _showUnavailable(
                            'Support center is not available yet.',
                          ),
                        ),
                      ),
                      SizedBox(width: 16 * scale),
                      Expanded(
                        child: _ProfileBottomAction(
                          key: const ValueKey('profile_action_Logout'),
                          icon: Icons.logout_rounded,
                          label: 'Logout',
                          scale: scale,
                          onTap: () => _showLogoutDialog(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openAchievements(BuildContext context) {
    final callback = widget.onOpenAchievements;
    if (callback != null) {
      callback();
      return;
    }
    context.push(AppRouter.myAchievementsPath);
  }

  void _openSports(BuildContext context) {
    final callback = widget.onOpenSports;
    if (callback != null) {
      callback();
      return;
    }
    context.push(AppRouter.mySportsPath);
  }

  void _openBookingHistory(BuildContext context) {
    final callback = widget.onOpenBookingHistory;
    if (callback != null) {
      callback();
      return;
    }
    context.push(AppRouter.bookingHistoryPath);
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

  void _showLogoutDialog(BuildContext context) {
    final scale = context.sportoScale;
    final tokens = context.sporto;
    showDialog<void>(
      context: context,
      barrierColor: const Color(0xCC090C10),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 24 * scale),
          child: Container(
            padding: EdgeInsets.all(20 * scale),
            decoration: BoxDecoration(
              color: tokens.cardElevated,
              borderRadius: BorderRadius.circular(20 * scale),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 18 * scale,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 8 * scale),
                Text(
                  'Are you sure you want to logout?',
                  style: TextStyle(
                    fontSize: 13 * scale,
                    fontWeight: FontWeight.w500,
                    color: tokens.muted,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 20 * scale),
                Row(
                  children: [
                    Expanded(
                      child: _DialogAction(
                        label: 'Cancel',
                        background: Colors.white.withValues(alpha: 0.06),
                        textColor: tokens.muted,
                        scale: scale,
                        onTap: () => Navigator.of(dialogContext).pop(),
                      ),
                    ),
                    SizedBox(width: 12 * scale),
                    Expanded(
                      child: _DialogAction(
                        label: 'Logout',
                        background: tokens.red,
                        textColor: Colors.white,
                        scale: scale,
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          clearRefereeUserState();
                          context.read<AuthBloc>().add(LogoutRequestedEvent());
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileHeaderRow extends StatelessWidget {
  final String name;
  final String? secondary;
  final String? sport;
  final int? experienceYears;
  final double? walletBalance;
  final String? currency;
  final VoidCallback onWalletTap;
  final double scale;

  const _ProfileHeaderRow({
    required this.name,
    required this.secondary,
    required this.sport,
    required this.experienceYears,
    required this.walletBalance,
    required this.currency,
    required this.onWalletTap,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final walletLabel = walletBalance == null
        ? null
        : formatCompactCurrencyAmount(
            walletBalance,
            currency: currency,
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: '$name avatar',
          image: true,
          child: Container(
            width: 52 * scale,
            height: 52 * scale,
            padding: EdgeInsets.all(2 * scale),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: tokens.gold,
                width: 1.5,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.card,
              ),
              alignment: Alignment.center,
              child: Text(
                _initials(name),
                style: TextStyle(
                  fontSize: 16 * scale,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 12 * scale),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                softWrap: true,
                style: TextStyle(
                  fontSize: 15 * scale,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
              if (secondary != null) ...[
                SizedBox(height: 2 * scale),
                Text(
                  secondary!,
                  style: TextStyle(
                    fontSize: 10 * scale,
                    fontWeight: FontWeight.w600,
                    color: tokens.textTertiary,
                    height: 1.3,
                  ),
                ),
              ],
              if (sport != null || experienceYears != null) ...[
                SizedBox(height: 2 * scale),
                Wrap(
                  spacing: 6 * scale,
                  runSpacing: 2 * scale,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (sport != null) ...[
                      Icon(
                        Icons.verified_rounded,
                        size: 14 * scale,
                        color: tokens.accentGreen,
                      ),
                      Text(
                        sport!,
                        style: TextStyle(
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.w500,
                          color: tokens.accentGreen,
                          height: 1.25,
                        ),
                      ),
                    ],
                    if (sport != null && experienceYears != null)
                      Text(
                        '·',
                        style: TextStyle(
                          fontSize: 12 * scale,
                          color: tokens.muted,
                          height: 1.25,
                        ),
                      ),
                    if (experienceYears != null)
                      Text(
                        '$experienceYears yrs',
                        style: TextStyle(
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (walletLabel != null) ...[
          SizedBox(width: 8 * scale),
          Semantics(
            button: true,
            label: 'Wallet balance $walletLabel',
            child: SizedBox(
              height: 44 * scale,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const ValueKey('profile_wallet_pill'),
                  onTap: onWalletTap,
                  borderRadius: BorderRadius.circular(8 * scale),
                  child: Center(
                    child: Container(
                      height: 26 * scale,
                      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
                      decoration: BoxDecoration(
                        color: const Color(0x1AE1263F),
                        borderRadius: BorderRadius.circular(8 * scale),
                        border: Border.all(
                          color: const Color(0x14F3EEE2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.currency_rupee_rounded,
                            size: 12 * scale,
                            color: tokens.gold,
                          ),
                          SizedBox(width: 2 * scale),
                          SportoGradientText(
                            walletLabel,
                            gradient: tokens.gradientGold,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 12 * scale,
                              fontWeight: FontWeight.w600,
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
          ),
        ],
      ],
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  final String value;
  final String label;
  final double scale;

  const _ProfileStatTile({
    required this.value,
    required this.label,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Semantics(
      container: true,
      label: '$label: $value',
      child: Container(
        height: 57 * scale,
        padding: EdgeInsets.symmetric(horizontal: 8 * scale),
        decoration: BoxDecoration(
          color: tokens.gold.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(16 * scale),
          border: Border.all(
            color: tokens.gold.withValues(alpha: 0.30),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 16 * scale,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
            ),
            SizedBox(height: 3 * scale),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12 * scale,
                fontWeight: FontWeight.w500,
                color: tokens.muted,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem {
  final Key? key;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool emphasized;

  const _ProfileMenuItem({
    this.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.emphasized = false,
  });
}

class _ProfileMenuRow extends StatelessWidget {
  final _ProfileMenuItem item;
  final double scale;
  final bool subdued;

  const _ProfileMenuRow({
    required this.item,
    required this.scale,
    this.subdued = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final height = item.emphasized ? 58.0 : 46.0;
    final labelStyle = TextStyle(
      fontSize: 14 * scale,
      fontWeight: item.emphasized ? FontWeight.w600 : FontWeight.w500,
      color: subdued
          ? tokens.muted
          : (item.emphasized ? Colors.white : tokens.muted),
      height: 1.25,
    );

    return Semantics(
      button: item.onTap != null,
      label: item.label,
      child: Material(
        key: item.key,
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(16 * scale),
          child: Container(
            constraints: BoxConstraints(minHeight: height * scale),
            padding: EdgeInsets.symmetric(
              horizontal: 12 * scale,
              vertical: subdued ? 0 : 8 * scale,
            ),
            decoration: BoxDecoration(
              color: tokens.card,
              borderRadius: BorderRadius.circular(16 * scale),
              border: subdued
                  ? null
                  : Border.all(color: Colors.white.withValues(alpha: 0.03)),
            ),
            child: Row(
              children: [
                if (subdued)
                  Icon(
                    item.icon,
                    size: 20 * scale,
                    color: tokens.muted,
                  )
                else
                  Container(
                    width: 34 * scale,
                    height: 34 * scale,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10 * scale),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      item.icon,
                      size: 19 * scale,
                      color: Colors.white,
                    ),
                  ),
                SizedBox(width: subdued ? 10 * scale : 14 * scale),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: labelStyle,
                  ),
                ),
                if (!subdued)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18 * scale,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileBottomAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final double scale;
  final VoidCallback onTap;

  const _ProfileBottomAction({
    super.key,
    required this.icon,
    required this.label,
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16 * scale),
          child: Container(
            height: 52 * scale,
            constraints: BoxConstraints(minHeight: 44 * scale),
            decoration: BoxDecoration(
              color: tokens.panel,
              borderRadius: BorderRadius.circular(16 * scale),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20 * scale, color: Colors.white),
                SizedBox(width: 8 * scale),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14 * scale,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogAction extends StatelessWidget {
  final String label;
  final Color background;
  final Color textColor;
  final double scale;
  final VoidCallback onTap;

  const _DialogAction({
    required this.label,
    required this.background,
    required this.textColor,
    required this.scale,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12 * scale),
          child: Container(
            height: 44 * scale,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12 * scale),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14 * scale,
                fontWeight: FontWeight.w700,
                color: textColor,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  final double scale;

  const _ProfileSkeleton({required this.scale});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Semantics(
        label: 'Loading profile',
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(20 * scale),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SkeletonCircle(size: 52 * scale),
                  SizedBox(width: 12 * scale),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonLine(width: 150 * scale, height: 16),
                        SizedBox(height: 8 * scale),
                        SkeletonLine(width: 110 * scale, height: 12),
                        SizedBox(height: 8 * scale),
                        SkeletonLine(width: 130 * scale, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18 * scale),
              Row(
                children: [
                  Expanded(
                    child: SportoSkeletonCard(
                      height: 57 * scale,
                      borderRadius: 16 * scale,
                    ),
                  ),
                  SizedBox(width: 10 * scale),
                  Expanded(
                    child: SportoSkeletonCard(
                      height: 57 * scale,
                      borderRadius: 16 * scale,
                    ),
                  ),
                  SizedBox(width: 10 * scale),
                  Expanded(
                    child: SportoSkeletonCard(
                      height: 57 * scale,
                      borderRadius: 16 * scale,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20 * scale),
              for (var i = 0; i < 6; i++) ...[
                SportoSkeletonCard(
                  height: (i < 3 ? 58 : 46) * scale,
                  borderRadius: 16 * scale,
                ),
                SizedBox(height: 10 * scale),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList(growable: false);
  if (parts.length >= 2) {
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
  return parts.isNotEmpty ? parts[0][0].toUpperCase() : '?';
}
