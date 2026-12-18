import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polyflow/theme/liquid_glass_tokens.dart';
import 'package:polyflow/widgets/liquid_glass/liquid_glass_card.dart';

void main() {
  testWidgets('Liquid glass theme tokens and card smoke test', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: LiquidGlassTokens.voidBlack,
        ),
        home: const Scaffold(
          body: LiquidGlassCard(
            child: Text('Pollyflow'),
          ),
        ),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Pollyflow'), findsOneWidget);
    expect(LiquidGlassTokens.nowLine, isNot(equals(LiquidGlassTokens.accent)));
  });
}
