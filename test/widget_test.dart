import 'package:calculator_flutter/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> tapKey(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(ValueKey('key-$label')));
  await tester.pump();
}

void main() {
  testWidgets('calculates basic operations', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKey(tester, '2');
    await tapKey(tester, '+');
    await tapKey(tester, '3');
    await tapKey(tester, '=');

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-display')))
          .data,
      '5',
    );
  });

  testWidgets('shows an error for division by zero and clears it', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKey(tester, '8');
    await tapKey(tester, '÷');
    await tapKey(tester, '0');
    await tapKey(tester, '=');
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-display')))
          .data,
      'Error',
    );

    await tapKey(tester, 'AC');
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-display')))
          .data,
      '0',
    );
  });

  testWidgets('supports decimal input and backspace', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKey(tester, '1');
    await tapKey(tester, '.');
    await tapKey(tester, '2');
    await tapKey(tester, '⌫');

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('calculator-display')))
          .data,
      '1.',
    );
  });
}
