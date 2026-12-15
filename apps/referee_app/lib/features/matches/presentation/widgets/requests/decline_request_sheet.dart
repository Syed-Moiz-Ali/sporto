// Figma 11 decline sheet — "Decline Booking" / "Select a reason" / Submit.
// Reusable from the Incoming Requests list and Request Details.
import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_request_widgets.dart';
import 'request_flow_helpers.dart';
import 'request_tokens.dart';

Future<DeclineReasonResult?> showDeclineRequestSheet(
  BuildContext context, {
  required RefereeMatchRequestResponse request,
}) {
  return showModalBottomSheet<DeclineReasonResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0xCC090C10),
    builder: (_) => _DeclineRequestSheet(request: request),
  );
}

class _DeclineRequestSheet extends StatefulWidget {
  final RefereeMatchRequestResponse request;

  const _DeclineRequestSheet({required this.request});

  @override
  State<_DeclineRequestSheet> createState() => _DeclineRequestSheetState();
}

class _DeclineRequestSheetState extends State<_DeclineRequestSheet> {
  final TextEditingController _noteController = TextEditingController();
  int _selected = 0;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _isOther => kDeclineReasonOptions[_selected].label == 'Other';

  String get _reason {
    final label = kDeclineReasonOptions[_selected].label;
    if (_isOther) {
      final note = _noteController.text.trim();
      if (note.isNotEmpty) return 'Other: $note';
    }
    return label;
  }

  void _submit() {
    Navigator.of(context).pop(
      DeclineReasonResult(
        reason: _reason,
        note: _isOther ? _noteController.text.trim() : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final media = MediaQuery.of(context);
    final isBooking = widget.request.isBooking;
    final title = isBooking ? 'Decline Booking' : 'Decline Request';
    final subtitle = isBooking
        ? 'Are you unable to take this match?'
        : 'Are you unable to take this assignment?';
    final description = isBooking
        ? "Please let us know why you're declining this referee request."
        : "Please let us know why you're declining this match request.";
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: media.size.height * 0.94,
          ),
          child: Container(
            key: const ValueKey('decline_reason_sheet'),
            width: double.infinity,
            decoration: BoxDecoration(
              color: RequestTokens.sheet,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(30 * scale),
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20 * scale,
                12 * scale,
                20 * scale,
                20 * scale + media.padding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Semantics(
                      button: true,
                      label: 'Close',
                      child: GestureDetector(
                        key: const ValueKey('decline_sheet_close'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(context).pop(),
                        child: SizedBox(
                          width: 44 * scale,
                          height: 44 * scale,
                          child: Center(
                            child: Container(
                              width: 32 * scale,
                              height: 32 * scale,
                              decoration: BoxDecoration(
                                color: const Color(0x1AFFFFFF),
                                borderRadius: BorderRadius.circular(10 * scale),
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18 * scale,
                                color: RequestTokens.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 6 * scale),
                  RefereeGradientText(
                    title,
                    gradient: RequestTokens.blueGradient,
                    textAlign: TextAlign.center,
                    style: requestText(
                      scale: scale,
                      size: 20,
                      weight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 10 * scale),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: requestText(
                      scale: scale,
                      size: 14,
                      weight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 2 * scale),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: requestText(
                      scale: scale,
                      size: 12,
                      weight: FontWeight.w400,
                      color: RequestTokens.textMuted,
                    ),
                  ),
                  SizedBox(height: 20 * scale),
                  Text(
                    'Select a reason',
                    style: requestText(
                      scale: scale,
                      size: 14,
                      color: RequestTokens.textMuted,
                    ),
                  ),
                  SizedBox(height: 8 * scale),
                  for (var i = 0; i < kDeclineReasonOptions.length; i++) ...[
                    if (i > 0) SizedBox(height: 8 * scale),
                    _ReasonOption(
                      scale: scale,
                      label: kDeclineReasonOptions[i].label,
                      selected: _selected == i,
                      onTap: () => setState(() => _selected = i),
                    ),
                  ],
                  if (_isOther) ...[
                    SizedBox(height: 16 * scale),
                    Text(
                      'Optional note',
                      style: requestText(
                        scale: scale,
                        size: 14,
                        color: RequestTokens.textMuted,
                      ),
                    ),
                    SizedBox(height: 8 * scale),
                    TextField(
                      key: const ValueKey('decline_reason_note'),
                      controller: _noteController,
                      maxLines: 2,
                      minLines: 1,
                      textInputAction: TextInputAction.done,
                      style: requestText(scale: scale, size: 14),
                      decoration: InputDecoration(
                        hintText: 'Tell the partner why...',
                        hintStyle: requestText(
                          scale: scale,
                          size: 14,
                          color: RequestTokens.textMuted,
                        ),
                        filled: true,
                        fillColor: RequestTokens.background,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14 * scale,
                          vertical: 12 * scale,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14 * scale),
                          borderSide: const BorderSide(
                            color: Color(0x33FFFFFF),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14 * scale),
                          borderSide: const BorderSide(
                            color: Color(0x33FFFFFF),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14 * scale),
                          borderSide: const BorderSide(
                            color: RequestTokens.blue,
                          ),
                        ),
                      ),
                    ),
                  ],
                  SizedBox(height: 20 * scale),
                  Center(
                    child: Semantics(
                      button: true,
                      label: 'Submit decline reason',
                      child: GestureDetector(
                        key: const ValueKey('decline_submit_button'),
                        behavior: HitTestBehavior.opaque,
                        onTap: _submit,
                        child: Container(
                          width: 214 * scale,
                          height: 48 * scale,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16 * scale),
                            gradient: RequestTokens.blueGradient,
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x4D4FBAF0),
                                blurRadius: 30,
                                offset: Offset(2, 10),
                              ),
                              BoxShadow(
                                color: Color(0x1A000000),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            'Submit',
                            style: requestText(
                              scale: scale,
                              size: 16,
                              weight: FontWeight.w700,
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
      ),
    );
  }
}

class _ReasonOption extends StatelessWidget {
  final double scale;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ReasonOption({
    required this.scale,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: 48 * scale),
          padding: EdgeInsets.symmetric(
            horizontal: 14 * scale,
            vertical: 8 * scale,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14 * scale),
            color: selected ? const Color(0x14F4B41A) : RequestTokens.sheet,
            border: Border.all(
              color:
                  selected ? const Color(0x80F4B41A) : const Color(0x33FFFFFF),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 18 * scale,
                height: 18 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? RequestTokens.amber
                        : RequestTokens.textMuted,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 8 * scale,
                          height: 8 * scale,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: RequestTokens.amber,
                          ),
                        ),
                      )
                    : null,
              ),
              SizedBox(width: 10 * scale),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: requestText(scale: scale, size: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
