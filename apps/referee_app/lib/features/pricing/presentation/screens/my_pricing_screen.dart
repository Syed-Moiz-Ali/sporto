import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../core/di/dependency_injector.dart';

/// Saves a pricing change: amount edit ([unitAmount] set) or status toggle
/// ([status] set: 1 active, 2 inactive). Exactly one is non-null per call.
typedef PricingRateSaver = Future<void> Function(
  RefereeBookingRateItem item,
  double? unitAmount,
  int? status,
);

/// My Pricing (Figma 111–113), backed by the live booking-rates API:
/// `GET/POST /v1/referee/bookings/rates`, `PUT /v1/referee/bookings/rates/{id}`.
/// Rows are the API's sport × HOURLY/DAILY items; the effective price is the
/// personal rate when present, otherwise the shared sport rate. Editing a
/// shared-only row creates the personal rate; toggling requires one.
class MyPricingScreen extends StatefulWidget {
  const MyPricingScreen({
    super.key,
    this.ratesLoader,
    this.rateSaver,
    this.remoteDataSource,
  });

  /// Test seam: loads rate rows without network.
  final Future<List<RefereeBookingRateItem>> Function()? ratesLoader;

  /// Test seam: captures/applies saves without network.
  final PricingRateSaver? rateSaver;

  /// Optional datasource override (defaults to the app DI instance).
  final RefereeRemoteDataSource? remoteDataSource;

  @override
  State<MyPricingScreen> createState() => _MyPricingScreenState();
}

class _MyPricingScreenState extends State<MyPricingScreen> {
  static const _green = Color(0xFF2BB673);
  static const _disabled = Color(0xFF666666);
  static const _card = Color(0x991C2026);
  static const _trackOff = Color(0xFFAAAAAA);
  static const _thumbOff = Color(0xFFE3E5E5);

  List<RefereeBookingRateItem>? _items;
  Object? _error;
  final Set<String> _savingKeys = {};

  RefereeRemoteDataSource get _remote =>
      widget.remoteDataSource ??
      DependencyInjector.instance.refereeRemoteDataSource;

  String _keyOf(RefereeBookingRateItem item) =>
      '${item.sportId}_${item.bookingType}';

  String _titleOf(RefereeBookingRateItem item) {
    final sport = item.sportName?.trim().isNotEmpty == true
        ? item.sportName!.trim()
        : 'Sport';
    final type = item.bookingType == 'DAILY' ? 'Daily' : 'Hourly';
    return '$sport $type';
  }

  String _priceLabel(RefereeBookingRateItem item) {
    final amount = item.effectiveUnitAmount;
    if (amount == null) return '—';
    final whole = amount == amount.roundToDouble();
    final numeric =
        whole ? _grouped(amount.toInt()) : amount.toStringAsFixed(2);
    return '\u20B9$numeric';
  }

  /// Indian digit grouping (1,400 / 12,34,567) without a formatter package.
  static String _grouped(int value) {
    final sign = value < 0 ? '-' : '';
    final digits = value.abs().toString();
    if (digits.length <= 3) return '$sign$digits';
    final tail = digits.substring(digits.length - 3);
    var head = digits.substring(0, digits.length - 3);
    final parts = <String>[tail];
    while (head.length > 2) {
      parts.insert(0, head.substring(head.length - 2));
      head = head.substring(0, head.length - 2);
    }
    parts.insert(0, head);
    return '$sign${parts.join(',')}';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final loader = widget.ratesLoader;
      final items = loader != null
          ? await loader()
          : (await _remote.getBookingRatesData()).items;
      if (!mounted) return;
      setState(() {
        _items = List<RefereeBookingRateItem>.of(items);
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  Future<void> _save(
    RefereeBookingRateItem item, {
    double? unitAmount,
    int? status,
  }) async {
    final key = _keyOf(item);
    if (_savingKeys.contains(key)) return;
    final index = _items?.indexOf(item) ?? -1;
    final previous = index >= 0 ? _items![index] : item;
    setState(() {
      _savingKeys.add(key);
      if (index >= 0) {
        _items![index] = item.copyWith(
          unitAmount: unitAmount,
          status: status,
        );
      }
    });
    try {
      final saver = widget.rateSaver;
      if (saver != null) {
        await saver(item, unitAmount, status);
      } else if (item.id == null) {
        await _remote.createBookingRate(
          sportId: item.sportId!,
          bookingType: item.bookingType!,
          unitAmount: unitAmount!,
        );
        await _load();
      } else {
        await _remote.updateBookingRate(
          item.id!,
          unitAmount: unitAmount,
          status: status,
        );
        await _load();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (index >= 0 && index < (_items?.length ?? 0)) {
          _items![index] = previous;
        }
      });
      final message = error is SportoApiException
          ? error.message
          : 'Unable to save pricing.';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _savingKeys.remove(key));
    }
  }

  Future<void> _editPrice(RefereeBookingRateItem item) async {
    final amount = item.effectiveUnitAmount;
    final initialText = amount == null
        ? ''
        : amount == amount.roundToDouble()
            ? '${amount.toInt()}'
            : amount.toStringAsFixed(2);
    final saved = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0xCC090C10),
      isScrollControlled: true,
      builder: (context) => _EditPriceSheet(
        title: _titleOf(item),
        initialText: initialText,
      ),
    );
    if (saved == null || !mounted) return;
    await _save(item, unitAmount: saved);
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final items = _items;

    return Scaffold(
      backgroundColor: const Color(0xFF090C10),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _PricingHeader(onBack: () => context.pop()),
            SizedBox(height: 10 * scale),
            Expanded(
              child: _error != null && items == null
                  ? _PricingErrorState(onRetry: _load)
                  : items == null
                      ? const _PricingLoadingState()
                      : items.isEmpty
                          ? const _PricingEmptyState()
                          : ListView.separated(
                              padding: EdgeInsets.fromLTRB(
                                20 * scale,
                                0,
                                20 * scale,
                                24 * scale + bottomInset,
                              ),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: 10 * scale),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                final key = _keyOf(item);
                                return _PricingCard(
                                  title: _titleOf(item),
                                  priceLabel: _priceLabel(item),
                                  enabled: item.isActive,
                                  showToggle: item.hasPersonalRate,
                                  busy: _savingKeys.contains(key),
                                  green: _green,
                                  disabled: _disabled,
                                  card: _card,
                                  trackOff: _trackOff,
                                  thumbOff: _thumbOff,
                                  scale: scale,
                                  cardKey: ValueKey('pricing_card_$key'),
                                  toggleKey: ValueKey('pricing_toggle_$key'),
                                  onToggle: (value) => _save(
                                    item,
                                    status: value ? 1 : 2,
                                  ),
                                  onEdit: () => _editPrice(item),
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

class _PricingHeader extends StatelessWidget {
  final VoidCallback onBack;

  const _PricingHeader({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Padding(
      padding: EdgeInsets.only(left: 16 * scale, right: 20 * scale),
      child: SizedBox(
        height: 44 * scale,
        child: Row(
          children: [
            Semantics(
              button: true,
              label: 'Back',
              child: SizedBox(
                width: 44 * scale,
                height: 44 * scale,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: const ValueKey('pricing_back'),
                    onTap: onBack,
                    borderRadius: BorderRadius.circular(12 * scale),
                    child: Center(
                      child: Container(
                        width: 36 * scale,
                        height: 36 * scale,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10 * scale),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18 * scale,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 6 * scale),
            Text(
              'My Pricing',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18 * scale,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PricingLoadingState extends StatelessWidget {
  const _PricingLoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      key: ValueKey('pricing_loading'),
      child: CircularProgressIndicator(color: Color(0xFF2BB673)),
    );
  }
}

class _PricingErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _PricingErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Center(
      key: const ValueKey('pricing_error'),
      child: Padding(
        padding: EdgeInsets.all(24 * scale),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Unable to load pricing',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16 * scale,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8 * scale),
            Text(
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFFA0A0A0),
                fontSize: 13 * scale,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 16 * scale),
            Semantics(
              button: true,
              label: 'Retry loading pricing',
              child: SizedBox(
                height: 44 * scale,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: const ValueKey('pricing_retry'),
                    onTap: onRetry,
                    borderRadius: BorderRadius.circular(14 * scale),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20 * scale),
                      child: Center(
                        child: Text(
                          'Retry',
                          style: TextStyle(
                            color: const Color(0xFFF4B41A),
                            fontSize: 15 * scale,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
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

class _PricingEmptyState extends StatelessWidget {
  const _PricingEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'No pricing rates available',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFFA0A0A0),
            fontSize: 14 * context.sportoScale,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _PricingCard extends StatelessWidget {
  const _PricingCard({
    required this.title,
    required this.priceLabel,
    required this.enabled,
    required this.showToggle,
    required this.busy,
    required this.green,
    required this.disabled,
    required this.card,
    required this.trackOff,
    required this.thumbOff,
    required this.scale,
    required this.cardKey,
    required this.toggleKey,
    required this.onToggle,
    required this.onEdit,
  });

  final String title;
  final String priceLabel;
  final bool enabled;
  final bool showToggle;
  final bool busy;
  final Color green;
  final Color disabled;
  final Color card;
  final Color trackOff;
  final Color thumbOff;
  final double scale;
  final Key cardKey;
  final Key toggleKey;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final titleColor = enabled ? Colors.white : disabled;
    return Container(
      height: 62 * scale,
      padding:
          EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 6 * scale),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14 * scale),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.04),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: 'Edit $title',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: cardKey,
                  onTap: busy ? null : onEdit,
                  borderRadius: BorderRadius.circular(10 * scale),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: 44 * scale),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 16 * scale,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                        SizedBox(height: 2 * scale),
                        if (enabled)
                          SportoGradientText(
                            priceLabel,
                            maxLines: 1,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF99FFA3), Color(0xFF68EE76)],
                            ),
                            style: TextStyle(
                              fontSize: 14 * scale,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                            ),
                          )
                        else
                          Text(
                            priceLabel,
                            maxLines: 1,
                            style: TextStyle(
                              color: disabled,
                              fontSize: 14 * scale,
                              fontWeight: FontWeight.w500,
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
          if (showToggle) ...[
            SizedBox(width: 8 * scale),
            _Toggle(
              key: toggleKey,
              label: '$title enabled',
              value: enabled,
              onChanged: busy ? (_) {} : onToggle,
              trackOff: trackOff,
              thumbOff: thumbOff,
              green: green,
            ),
          ],
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.trackOff,
    required this.thumbOff,
    required this.green,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color trackOff;
  final Color thumbOff;
  final Color green;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 160);
    return Semantics(
      button: true,
      toggled: value,
      label: label,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onChanged(!value),
            borderRadius: BorderRadius.circular(22),
            child: Center(
              child: AnimatedContainer(
                duration: duration,
                width: 40,
                height: 20,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: value ? green : trackOff,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AnimatedAlign(
                  duration: duration,
                  alignment:
                      value ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: value ? Colors.white : thumbOff,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditPriceSheet extends StatefulWidget {
  const _EditPriceSheet({
    required this.title,
    required this.initialText,
  });

  final String title;
  final String initialText;

  @override
  State<_EditPriceSheet> createState() => _EditPriceSheetState();
}

class _EditPriceSheetState extends State<_EditPriceSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    final scale = context.sportoScale;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1C2026),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20 * scale,
              20 * scale,
              20 * scale,
              20 * scale + bottomSafe,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: SportoGradientText(
                        'Edit Price',
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF7AD3FF), Color(0xFF4FBAF0)],
                        ),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: 'Close',
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: const ValueKey('pricing_close'),
                            onTap: () => Navigator.of(context).pop(),
                            borderRadius: BorderRadius.circular(12),
                            child: Center(
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20 * scale),
                Text(
                  widget.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22 * scale,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                SizedBox(height: 18 * scale),
                Text(
                  'Enter Price',
                  style: TextStyle(
                    color: const Color(0xFFA0A0A0),
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 8 * scale),
                TextField(
                  key: const ValueKey('pricing_price_field'),
                  controller: controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter price',
                    hintStyle: const TextStyle(color: Color(0xFF666666)),
                    filled: true,
                    fillColor: const Color(0xFF1C2026),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16 * scale,
                      vertical: 14 * scale,
                    ),
                    constraints: const BoxConstraints(minHeight: 48),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0x33FFFFFF)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF7AD3FF)),
                    ),
                  ),
                ),
                SizedBox(height: 22 * scale),
                Center(
                  child: Semantics(
                    button: true,
                    label: 'Submit',
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const ValueKey('pricing_submit'),
                        onTap: () {
                          final value = double.tryParse(controller.text.trim());
                          if (value == null || value <= 0) return;
                          Navigator.of(context).pop(value);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 214,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7AD3FF), Color(0xFF4FBAF0)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'Submit',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16 * scale,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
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
