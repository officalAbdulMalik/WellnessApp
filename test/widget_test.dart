import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:tarn/app_state.dart';
import 'package:tarn/main.dart';

void main() {
  testWidgets('onboarding leads to the library and a session opens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TarnApp(state: AppState()));
    expect(find.text('A calmer minute starts here'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('What would you like more of?'), findsOneWidget);

    await tester.tap(find.text('Show my sessions'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Sessions'), findsWidgets);
    expect(find.text('Box breath'), findsOneWidget);

    await tester.tap(find.text('Box breath'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('What you will do'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });
}
