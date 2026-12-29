import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tarn/main.dart';
import 'package:tarn/services/purchases.dart';

import 'support/fakes.dart';

Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> step(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await step(tester);
}

void main() {
  testWidgets('guest flow: onboarding, library, session, player', (tester) async {
    await phone(tester);
    final h = Harness(accounts: false);
    await h.state.start();
    await tester.pumpWidget(TarnApp(state: h.state));
    expect(find.text('A calmer minute starts here'), findsOneWidget);
    expect(find.text('I already have an account'), findsNothing);

    await tap(tester, find.text('Get started'));
    await tap(tester, find.text('Show my sessions'));
    expect(find.text('Box breath'), findsOneWidget);
    expect(h.state.onboarded, isTrue);

    await tap(tester, find.text('Box breath'));
    expect(find.text('What you will do'), findsOneWidget);
    await tap(tester, find.text('Start'));
    expect(find.text('Get comfortable'), findsOneWidget);

    // Leave the player so its ticker stops before the test ends.
    await tap(tester, find.bySemanticsLabel('End session'));
    expect(find.text('What you will do'), findsOneWidget);
  });

  testWidgets('creating an account during onboarding lands in the library', (tester) async {
    await phone(tester);
    final h = Harness();
    await h.state.start();
    await tester.pumpWidget(TarnApp(state: h.state));
    await tap(tester, find.text('Get started'));
    await tap(tester, find.text('Show my sessions'));
    expect(find.text('Keep your sessions safe'), findsOneWidget);

    await tap(tester, find.text('Create account'));
    expect(find.text('Enter your email address.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'me@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'short');
    await tap(tester, find.text('Create account'));
    expect(find.text('Choose a password with at least 8 characters.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'longpassword');
    await tap(tester, find.text('Create account'));
    expect(find.text('Sessions'), findsWidgets);
    expect(h.state.account?.email, 'me@example.com');
  });

  testWidgets('signing in with a wrong password shows the reason', (tester) async {
    await phone(tester);
    final h = Harness();
    await h.state.start();
    await tester.pumpWidget(TarnApp(state: h.state));
    await tap(tester, find.text('I already have an account'));
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'me@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'wrongpassword');
    await tap(tester, find.text('Sign in'));
    expect(find.text('The email or password is not correct.'), findsOneWidget);
  });

  testWidgets('locked session: paywall, failed purchase, then unlock and start', (tester) async {
    await phone(tester);
    final h = Harness(accounts: false);
    h.local.profiles[null] = {'onboarded': true};
    await h.state.start();
    await tester.pumpWidget(TarnApp(state: h.state));

    await tap(tester, find.text('Slow wave'));
    await tap(tester, find.text('Unlock to start'));
    expect(find.text('Unlock every session'), findsOneWidget);

    await tap(tester, find.text('Continue'));
    expect(find.text('The purchase did not go through. You have not been charged.'), findsOneWidget);
    expect(h.state.unlocked, isFalse);

    await tap(tester, find.text('Restore purchases'));
    expect(find.text('No purchases found to restore.'), findsOneWidget);

    h.purchases.buyResult = PurchaseResult.unlocked;
    await tap(tester, find.text('Continue'));
    expect(find.text('Every session is yours'), findsOneWidget);
    expect(h.state.unlocked, isTrue);

    await tap(tester, find.text('Start Slow wave'));
    expect(find.text('Get comfortable'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('End session'));
  });

  testWidgets('filters narrow the library and can be cleared', (tester) async {
    await phone(tester);
    final h = Harness(accounts: false);
    h.local.profiles[null] = {'onboarded': true};
    await h.state.start();
    await tester.pumpWidget(TarnApp(state: h.state));

    await tap(tester, find.byTooltip('Filters'));
    await tap(tester, find.text('Commute'));
    await tap(tester, find.text('Show sessions'));
    expect(find.text('Long exhale'), findsOneWidget);
    expect(find.text('Box breath'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await step(tester);
    expect(find.text('No sessions match'), findsOneWidget);
    await tap(tester, find.text('Clear filters'));
    expect(find.text('Box breath'), findsOneWidget);
  });

  testWidgets('settings: guest sees account options, sound choice is saved', (tester) async {
    await phone(tester);
    final h = Harness();
    h.local.profiles[null] = {'onboarded': true};
    await h.state.start();
    await tester.pumpWidget(TarnApp(state: h.state));

    await tap(tester, find.byTooltip('Settings'));
    expect(find.text('Create an account'), findsOneWidget);
    await tap(tester, find.text('Rain'));
    expect(h.state.profile.sound, 'Rain');
    await tap(tester, find.text('Support resources'));
    expect(find.textContaining('Tarn is not medical care.'), findsWidgets);
    expect(find.byType(BackButton), findsOneWidget);
  });
}
