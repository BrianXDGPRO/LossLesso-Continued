import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:losslesso/app/app.dart';

void main() {
  testWidgets('renders LOSSLESSO app shell', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: LosslessoApp()));
    await tester.pumpAndSettle();

    expect(find.text('LOSSLESSO'), findsWidgets);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
