import 'package:flutter/material.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_button.dart';
import 'liquid_glass_card.dart';

/// Rise-style Liquid Glass dialog over a dimmed page.
Future<T?> showLiquidGlassDialog<T>({
  required BuildContext context,
  required String title,
  String? message,
  Widget? content,
  String? confirmLabel,
  String? cancelLabel,
  VoidCallback? onConfirm,
  bool destructive = false,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: LiquidGlassTokens.springDuration,
    pageBuilder: (context, anim, secondary) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: LiquidGlassCard(
              animateIn: true,
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: LiquidGlassTokens.title(size: 18)),
                  if (message != null) ...[
                    const SizedBox(height: 10),
                    Text(message, style: LiquidGlassTokens.body()),
                  ],
                  if (content != null) ...[
                    const SizedBox(height: 14),
                    content,
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (cancelLabel != null)
                        Expanded(
                          child: LiquidGlassButton(
                            label: cancelLabel,
                            style: LiquidGlassButtonStyle.ghost,
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      if (confirmLabel != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: LiquidGlassButton(
                            label: confirmLabel,
                            accent: destructive
                                ? const Color(0xFFF87171)
                                : null,
                            onPressed: () {
                              onConfirm?.call();
                              Navigator.pop(context, true as T);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, anim, secondary, child) {
      final curved = CurvedAnimation(
        parent: anim,
        curve: LiquidGlassTokens.springCurve,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
