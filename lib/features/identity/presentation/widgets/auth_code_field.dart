import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_tokens/design_tokens.dart';

/// The four code boxes, backed by one real text field.
///
/// Four separate fields would mean four focus nodes, four caret positions and
/// four chances for the keyboard to jump mid-entry. One field under four drawn
/// boxes gives the same look with a single caret, and a screen reader reads it
/// as the one input it is.
class AuthCodeField extends StatelessWidget {
  const AuthCodeField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.length = 4,
    this.hasError = false,
    required this.semanticLabel,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int length;
  final bool hasError;
  final String semanticLabel;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      textField: true,
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: Listenable.merge([controller, focusNode]),
            builder: (context, _) {
              final text = controller.text;
              return Row(
                children: [
                  for (var index = 0; index < length; index++) ...[
                    if (index > 0) const SizedBox(width: AppDimensions.spaceMs),
                    Expanded(
                      child: _Box(
                        digit: index < text.length ? text[index] : null,
                        active: focusNode.hasFocus && index == text.length,
                        hasError: hasError,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          Positioned.fill(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: length,
              showCursor: false,
              enableInteractiveSelection: false,
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(length),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.digit,
    required this.active,
    required this.hasError,
  });

  final String? digit;
  final bool active;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor = hasError
        ? scheme.error
        : (active || digit != null ? scheme.primary : scheme.outlineVariant);
    return Container(
      height: 68,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: borderColor,
          width: active ? AppDimensions.focusRingWidth : 1,
        ),
      ),
      child: digit != null
          ? Text(
              digit!,
              style: AppTypography.number(
                size: 26,
                color: hasError ? scheme.error : scheme.onSurface,
              ),
            )
          : active
          ? Container(
              width: AppDimensions.focusRingWidth,
              height: 26,
              color: hasError ? scheme.error : scheme.primary,
            )
          : null,
    );
  }
}
