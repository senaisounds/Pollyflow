import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/liquid_glass_tokens.dart';

/// Live red current-time line with dot + clock badge for the DayView timeline.
class NowTimeIndicator extends StatelessWidget {
  final DateTime now;
  final double hourHeight;
  final double leftInset;

  const NowTimeIndicator({
    super.key,
    required this.now,
    required this.hourHeight,
    this.leftInset = 50,
  });

  @override
  Widget build(BuildContext context) {
    final top =
        (now.hour * hourHeight) + (now.minute / 60.0 * hourHeight) +
            (now.second / 3600.0 * hourHeight);
    final clock = DateFormat('h:mm').format(now);

    return Positioned(
      top: top,
      left: leftInset,
      right: 0,
      child: IgnorePointer(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 2,
              decoration: BoxDecoration(
                color: LiquidGlassTokens.nowLine,
                boxShadow: [
                  BoxShadow(
                    color: LiquidGlassTokens.nowGlow,
                    blurRadius: 10,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
            ),
            Positioned(
              left: -6,
              top: -5,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: LiquidGlassTokens.nowLine,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: LiquidGlassTokens.nowGlow,
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 4,
              top: -12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: LiquidGlassTokens.nowLine,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: LiquidGlassTokens.nowGlow,
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Text(
                  clock,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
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
