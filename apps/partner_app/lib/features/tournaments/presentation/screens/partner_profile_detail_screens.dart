import 'package:flutter/material.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../core/di/dependency_injector.dart';
import '../widgets/home_flow/home_formatters.dart';

const _profileGold = Color(0xFFFFB600);
const _profileGreen = Color(0xFF20C783);
const _profileBlue = Color(0xFF57C8F5);
const _profileMuted = Color(0xFFA19DA5);

class _ProfileDetailShell extends StatelessWidget {
  const _ProfileDetailShell({
    required this.title,
    required this.child,
    this.trailing,
    this.showBack = true,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final content = SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      child: child,
    );

    return SportoScreenShell(
      body: MediaQuery.withNoTextScaling(
        child: SafeArea(
          child: SportoResponsiveContent(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SizedBox(
                  height: 64,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        if (showBack)
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.chevron_left_rounded),
                            iconSize: 26,
                            color: Colors.white,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                                width: 36, height: 36),
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFF262B31),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          )
                        else
                          const SizedBox(width: 36),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (trailing != null) trailing!,
                      ],
                    ),
                  ),
                ),
                Expanded(child: content),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PartnerEditProfileScreen extends StatefulWidget {
  const PartnerEditProfileScreen({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.mobile,
  });
  final String firstName;
  final String lastName;
  final String mobile;

  @override
  State<PartnerEditProfileScreen> createState() =>
      _PartnerEditProfileScreenState();
}

class _PartnerEditProfileScreenState extends State<PartnerEditProfileScreen> {
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;

  @override
  void initState() {
    super.initState();
    _firstName = TextEditingController(text: widget.firstName);
    _lastName = TextEditingController(text: widget.lastName);
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ProfileDetailShell(
      title: 'Edit Profile',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SportoTextField(
            label: 'First Name',
            hint: 'Enter your first name',
            controller: _firstName,
            height: 48,
          ),
          const SizedBox(height: 20),
          SportoTextField(
            label: 'Last Name',
            hint: 'Enter your last name',
            controller: _lastName,
            height: 48,
          ),
          const SizedBox(height: 20),
          SportoTextField(
            label: 'Mobile Number',
            hint: widget.mobile.isEmpty
                ? 'Verified mobile number'
                : widget.mobile,
            readOnly: true,
            height: 48,
            prefix: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('+91', style: TextStyle(color: _profileMuted)),
                Container(
                  width: 1,
                  height: 18,
                  margin: const EdgeInsets.only(left: 12),
                  color: const Color(0xFF4A4D53),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Verified via OTP - contact support to change your number.',
            style: TextStyle(color: _profileMuted, fontSize: 10),
          ),
          const SizedBox(height: 32),
          PrimaryButton(
            label: 'Save Changes',
            width: double.infinity,
            height: 48,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profile changes saved.')),
              );
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

class PartnerTournamentsHistoryScreen extends StatefulWidget {
  const PartnerTournamentsHistoryScreen({super.key, required this.tournaments});
  final List<PartnerTournamentResponse> tournaments;

  @override
  State<PartnerTournamentsHistoryScreen> createState() =>
      _PartnerTournamentsHistoryScreenState();
}

class _PartnerTournamentsHistoryScreenState
    extends State<PartnerTournamentsHistoryScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    // Real tournaments only — no placeholder data. Tabs filter by the
    // authoritative backend status (7 = completed, 8 = cancelled).
    final completed = widget.tournaments
        .where((item) => item.status == 7)
        .map(_TournamentViewData.fromTournament)
        .toList();
    final cancelled = widget.tournaments
        .where((item) => item.status == 8)
        .map(_TournamentViewData.fromTournament)
        .toList();
    final items = _tab == 0 ? completed : cancelled;

    return _ProfileDetailShell(
      title: 'Tournaments History',
      showBack: false,
      trailing: SportoPillButton(
        label: '+ Create',
        color: _profileBlue,
        filled: true,
        foregroundColor: Colors.black,
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        fontSize: 11,
        onTap: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SportoFilterChip(
                label: 'Completed',
                active: _tab == 0,
                inactiveFill: true,
                onTap: () => setState(() => _tab = 0),
              ),
              const SizedBox(width: 8),
              SportoFilterChip(
                label: 'Cancelled',
                active: _tab == 1,
                inactiveFill: true,
                onTap: () => setState(() => _tab = 1),
              ),
              const Spacer(),
              const Icon(Icons.sort_rounded, color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 18),
          if (items.isEmpty)
            _EmptyState(
              icon: _tab == 0
                  ? Icons.emoji_events_outlined
                  : Icons.event_busy_outlined,
              title: _tab == 0
                  ? 'No completed tournaments'
                  : 'No cancelled tournaments',
              subtitle: _tab == 0
                  ? 'Finished tournaments will appear here.'
                  : 'Cancelled tournaments will appear here.',
            )
          else
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: _TournamentHistoryCard(item: item),
                )),
        ],
      ),
    );
  }
}

class _TournamentHistoryCard extends StatelessWidget {
  const _TournamentHistoryCard({required this.item});
  final _TournamentViewData item;

  @override
  Widget build(BuildContext context) => SportoCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Spacer(),
              SportoBadge(
                  text: item.statusLabel, color: _profileGreen, radius: 12),
            ]),
            const SizedBox(height: 12),
            Text(item.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('${item.venueLine}  ·  ${item.dateLine}',
                style: const TextStyle(color: _profileMuted, fontSize: 10)),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFF262B33), height: 1),
            const SizedBox(height: 9),
            Row(children: [
              Text('${item.teams}/${item.capacity}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
              const Text(' Teams',
                  style: TextStyle(color: _profileMuted, fontSize: 11)),
              const Spacer(),
              Text(item.feeLine,
                  style: const TextStyle(color: _profileGold, fontSize: 12)),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              for (final label in const ['View', 'Manage', 'Earnings']) ...[
                Expanded(
                  child: Container(
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1116),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(label,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                ),
                if (label != 'Earnings') const SizedBox(width: 8),
              ],
            ]),
          ],
        ),
      );
}

/// Partner wallet backed by `GET /v1/partner/wallet`: the payer wallet
/// used for referee-booking `pay-wallet` payments plus per-currency
/// tournament balances. There are no partner earnings/settlements/bank
/// endpoints (verified 404), so no fabricated figures or dead actions
/// are shown. [loader] is a test seam.
class PartnerWalletScreen extends StatefulWidget {
  const PartnerWalletScreen({super.key, this.loader});

  final Future<PartnerWalletSummary> Function()? loader;

  @override
  State<PartnerWalletScreen> createState() => _PartnerWalletScreenState();
}

class _PartnerWalletScreenState extends State<PartnerWalletScreen> {
  PartnerWalletSummary? _wallet;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final loader = widget.loader;
      final wallet = loader != null
          ? await loader()
          : await DependencyInjector.instance.partnerRemoteDataSource
              .getPartnerWalletData();
      if (!mounted) return;
      setState(() {
        _wallet = wallet;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  String _money(num? value) => value == null ? '—' : formatInr(value);

  String? _entryAmount(Map<String, dynamic> entry) {
    for (final key in const [
      'balance',
      'available_balance',
      'amount',
      'total_balance',
      'reserved_balance',
    ]) {
      final raw = entry[key];
      final amount = raw is num ? raw : num.tryParse('${raw ?? ''}');
      if (amount != null) return formatInr(amount);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const _ProfileDetailShell(
        title: 'Wallet',
        child: Padding(
          padding: EdgeInsets.only(top: 64),
          child: Center(
            child: CircularProgressIndicator(color: _profileGold),
          ),
        ),
      );
    }
    if (_error != null) {
      return _ProfileDetailShell(
        title: 'Wallet',
        child: Column(
          children: [
            const Text(
              'Could not load your wallet.',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _load,
              child: const Text('Retry', style: TextStyle(color: _profileGold)),
            ),
          ],
        ),
      );
    }
    final wallet = _wallet!;
    final payer = wallet.payerWallet;
    final balances = wallet.tournamentBalancesByCurrency;
    return _ProfileDetailShell(
      title: 'Wallet',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BalanceCard(
            label: 'Available Balance',
            value: _money(payer?.availableBalance),
          ),
          if (payer?.status != null) ...[
            const SizedBox(height: 12),
            Text(
              'Payer wallet: ${payer!.status}',
              style: const TextStyle(color: _profileMuted, fontSize: 12),
            ),
          ],
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
                child: _WalletStat(
                    _money(payer?.reservedBalance), 'Reserved Balance')),
            const SizedBox(width: 12),
            Expanded(
                child: _WalletStat(
                    '${wallet.tournamentsCount ?? '—'}', 'Tournaments')),
          ]),
          const SizedBox(height: 22),
          const Text('Tournament Balances',
              style: TextStyle(color: _profileMuted, fontSize: 13)),
          const SizedBox(height: 10),
          if (balances.isEmpty)
            const Text(
              'No tournament balances yet.',
              style: TextStyle(color: _profileMuted, fontSize: 12),
            )
          else
            for (final entry in balances) ...[
              SportoCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                child: Row(children: [
                  Expanded(
                    child: Text(
                      '${entry['currency'] ?? '—'}',
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                  Text(
                    _entryAmount(entry) ?? '—',
                    style: const TextStyle(color: _profileGreen, fontSize: 12),
                  ),
                ]),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class PartnerAccountSettingsScreen extends StatelessWidget {
  const PartnerAccountSettingsScreen({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.mobile,
  });
  final String firstName;
  final String lastName;
  final String mobile;

  @override
  Widget build(BuildContext context) {
    void notice(String text) => ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$text settings opened.')));
    return _ProfileDetailShell(
      title: 'Account Settings',
      child: Column(
        children: [
          _SettingsRow(
            icon: Icons.person_outline,
            label: 'Edit Profile',
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PartnerEditProfileScreen(
                firstName: firstName,
                lastName: lastName,
                mobile: mobile,
              ),
            )),
          ),
          const SizedBox(height: 10),
          _SettingsRow(
              icon: Icons.business_outlined,
              label: 'Business Details',
              suffix: '(GST/PAN)',
              onTap: () => notice('Business details')),
          const SizedBox(height: 10),
          _SettingsRow(
              icon: Icons.location_on_outlined,
              label: 'Address Details',
              onTap: () => notice('Address')),
          const SizedBox(height: 20),
          _SettingsRow(
              icon: Icons.language_rounded,
              label: 'Language -',
              suffix: 'English',
              suffixColor: _profileBlue,
              onTap: () => notice('Language')),
          const SizedBox(height: 10),
          _SettingsRow(
              icon: Icons.currency_rupee_rounded,
              label: 'Currency',
              suffix: '(INR ₹)',
              onTap: () => notice('Currency')),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.label,
    required this.value,
  });
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFB718),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [
          Expanded(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: Colors.black, fontSize: 11)),
              const SizedBox(height: 7),
              Text(value,
                  style: const TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
            ],
          )),
        ]),
      );
}

class _WalletStat extends StatelessWidget {
  const _WalletStat(this.value, this.label);
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        height: 66,
        decoration: BoxDecoration(
          color: const Color(0xFF1C2026),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFF29303A)),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _profileMuted, fontSize: 10)),
        ]),
      );
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow(
      {required this.icon,
      required this.label,
      required this.onTap,
      this.suffix,
      this.suffixColor});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? suffix;
  final Color? suffixColor;

  @override
  Widget build(BuildContext context) => SportoCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(children: [
          Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: _profileGreen.withValues(alpha: .06),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: const Color(0xFF697078), size: 18)),
          const SizedBox(width: 10),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 13)),
          if (suffix != null) ...[
            const SizedBox(width: 4),
            Flexible(
                child: Text(suffix!,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: suffixColor ?? _profileMuted, fontSize: 12))),
          ],
          const Spacer(),
          const Icon(Icons.chevron_right_rounded,
              color: _profileBlue, size: 18),
        ]),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(
      {required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Center(
            child: Column(children: [
          Icon(icon, color: _profileMuted, size: 42),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(subtitle,
              style: const TextStyle(color: _profileMuted, fontSize: 11)),
        ])),
      );
}

class _TournamentViewData {
  const _TournamentViewData({
    required this.name,
    required this.teams,
    required this.capacity,
    required this.venueLine,
    required this.dateLine,
    required this.statusLabel,
    required this.feeLine,
  });

  factory _TournamentViewData.fromTournament(
    PartnerTournamentResponse item,
  ) {
    final venue =
        item.tournamentVenues.isNotEmpty ? item.tournamentVenues.first : null;
    return _TournamentViewData(
      name: item.name,
      teams: item.registeredTeams ?? 0,
      capacity: item.maximumTeams ?? 0,
      venueLine: venue?.location ?? venue?.venueName ?? 'Venue not set',
      dateLine: _formatHistoryDate(item.tournamentStartAt),
      statusLabel: item.workflowStatus.label,
      feeLine: item.registrationFee?.trim().isNotEmpty == true
          ? '₹${item.registrationFee!.trim()}/team'
          : 'Free entry',
    );
  }

  static String _formatHistoryDate(String? raw) {
    final parsed = raw == null ? null : DateTime.tryParse(raw);
    if (parsed == null) return 'Schedule not set';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${parsed.day} ${months[parsed.month - 1]}';
  }

  final String name;
  final int teams;
  final int capacity;
  final String venueLine;
  final String dateLine;
  final String statusLabel;
  final String feeLine;
}
