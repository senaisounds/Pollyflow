import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polyflow/theme/liquid_glass_tokens.dart';
import 'package:polyflow/widgets/brand_logo.dart';
import 'package:polyflow/widgets/liquid_glass/liquid_glass_card.dart';

void main() {
  testWidgets('LiquidGlassCard renders branded content', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          backgroundColor: LiquidGlassTokens.voidBlack,
          body: LiquidGlassCard(
            child: Text('Bubble'),
          ),
        ),
      ),
    );
    expect(find.text('Bubble'), findsOneWidget);
  });

  testWidgets('BrandLogo shows Bubble wordmark', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BrandLogo(size: 40),
        ),
      ),
    );
    expect(find.text('Bubble'), findsOneWidget);
  });
}
