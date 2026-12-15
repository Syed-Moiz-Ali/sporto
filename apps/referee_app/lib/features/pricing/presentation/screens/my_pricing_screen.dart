import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

/// Local pricing slots until the referee pricing API exists.
///
/// The Figma export shows five fixed durations with a per-slot hourly price.
/// The backend does not expose pricing yet, so this is an in-memory editor;
/// it resets on app restart. Replace with the API model when available.
class PricingSlot {
  PricingSlot({
    required this.hours,
    required this.price,
    required this.enabled,
  });

  final int hours;
  double price;
  bool enabled;

  String get title => '$hours Hour Slot';
}

abstract final class PricingStore {
  static final List<PricingSlot> slots = [
    PricingSlot(hours: 1, price: 500, enabled: true),
    PricingSlot(hours: 4, price: 500, enabled: false),
    PricingSlot(hours: 8, price: 500, enabled: true),
    PricingSlot(hours: 10, price: 500, enabled: true),
    PricingSlot(hours: 12, price: 500, enabled: true),
  ];
}

class MyPricingScreen extends StatefulWidget {
  const MyPricingScreen({super.key});

  @override
  State<MyPricingScreen> createState() => _MyPricingScreenState();
}

class _MyPricingScreenState extends State<MyPricingScreen> {
  static const _green = Color(0xFF2BB673);
  static const _disabled = Color(0xFF666666);
  static const _card = Color(0x991C2026);
  static const _trackOff = Color(0xFFAAAAAA);
  static const _thumbOff = Color(0xFFE3E5E5);

  Future<void> _editPrice(PricingSlot slot) async {
    final controller = TextEditingController(
      text: slot.price.toStringAsFixed(0),
    );
    final saved = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0xCC090C10),
      isScrollControlled: true,
      builder: (context) => _EditPriceSheet(
        slot: slot,
        controller: controller,
      ),
    );
    if (saved != null) {
      setState(() => slot.price = saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: const Color(0xFF090C10),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PricingHeader(onBack: () => context.pop()),
            SizedBox(height: 10 * scale),
            Expanded(
              child: PricingStore.slots.isEmpty
                  ? const _PricingEmptyState()
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        20 * scale,
                        0,
                        20 * scale,
                        24 * scale + bottomInset,
                      ),
                      itemCount: PricingStore.slots.length,
                      separatorBuilder: (_, __) => SizedBox(height: 10 * scale),
                      itemBuilder: (context, index) {
                        final slot = PricingStore.slots[index];
                        return _PricingCard(
                          slot: slot,
                          green: _green,
                          disabled: _disabled,
                          card: _card,
                          trackOff: _trackOff,
                          thumbOff: _thumbOff,
                          scale: scale,
                          onToggle: (value) =>
                              setState(() => slot.enabled = value),
                          onEdit: () => _editPrice(slot),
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

class _PricingEmptyState extends StatelessWidget {
  const _PricingEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'No pricing slots available',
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
    required this.slot,
    required this.green,
    required this.disabled,
    required this.card,
    required this.trackOff,
    required this.thumbOff,
    required this.scale,
    required this.onToggle,
    required this.onEdit,
  });

  final PricingSlot slot;
  final Color green;
  final Color disabled;
  final Color card;
  final Color trackOff;
  final Color thumbOff;
  final double scale;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final titleColor = slot.enabled ? Colors.white : disabled;
    final price = '\u20B9${slot.price.toStringAsFixed(0)}';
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
              label: 'Edit ${slot.title}',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: ValueKey('pricing_card_${slot.hours}'),
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(10 * scale),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: 44 * scale),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slot.title,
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
                        if (slot.enabled)
                          SportoGradientText(
                            price,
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
                            price,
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
          SizedBox(width: 8 * scale),
          _Toggle(
            key: ValueKey('pricing_toggle_${slot.hours}'),
            label: '${slot.title} enabled',
            value: slot.enabled,
            onChanged: onToggle,
            trackOff: trackOff,
            thumbOff: thumbOff,
            green: green,
          ),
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

class _EditPriceSheet extends StatelessWidget {
  const _EditPriceSheet({
    required this.slot,
    required this.controller,
  });

  final PricingSlot slot;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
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
                  slot.title,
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
