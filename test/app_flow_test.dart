import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:harvestiq/app.dart';
import 'package:harvestiq/data/app_state.dart';
import 'package:harvestiq/screens/calculator/calculator_screen.dart';

Future<void> _settle(WidgetTester tester, [int pumps = 12]) async {
  for (var index = 0; index < pumps; index++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 12; attempt++) {
    if (finder.hitTestable().evaluate().isNotEmpty) break;
    await tester.dragFrom(const Offset(400, 400), const Offset(0, -280));
    await _settle(tester, 4);
  }
  expect(finder.hitTestable(), findsWidgets);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a farmer can explore the demo farm and open the calculator', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();

    await tester.pumpWidget(HarvestIqApp(state: state));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 800));
    await _settle(tester);

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await _settle(tester);

    expect(find.text('Explore a demo farm'), findsOneWidget);
    await tester.ensureVisible(find.text('Explore a demo farm'));
    await tester.tap(find.text('Explore a demo farm'));
    await _settle(tester, 18);

    expect(find.text('Every plot has potential.'), findsOneWidget);
    expect(find.text('Registered plots').hitTestable(), findsWidgets);

    await tester.tap(find.text('My Plots'));
    await _settle(tester, 15);
    await _reveal(tester, find.text('Kibuye hill plot'));
    expect(find.text('Kibuye hill plot').hitTestable(), findsOneWidget);
    await _reveal(tester, find.text('Muyanza bean plot'));
    expect(find.text('Muyanza bean plot').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Calculate'));
    await _settle(tester, 15);
    expect(find.byType(CalculatorScreen), findsOneWidget);
    expect(find.text('Use a saved plot'), findsOneWidget);
  });

  testWidgets('onboarding and dashboard survive the largest text size', (tester) async {
    SharedPreferences.setMockInitialValues({'harvestiq.settings.v1': '{"textScale": 1.3}'});
    final state = AppState();
    await state.initialise();

    await tester.pumpWidget(HarvestIqApp(state: state));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 800));
    await _settle(tester);

    expect(tester.takeException(), isNull, reason: 'onboarding layout');
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await _settle(tester);
    expect(tester.takeException(), isNull, reason: 'sign in layout');

    await tester.ensureVisible(find.text('Explore a demo farm'));
    await tester.tap(find.text('Explore a demo farm'));
    await _settle(tester, 18);

    expect(find.text('Every plot has potential.'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'dashboard layout');
  });

  testWidgets('onboarding and dashboard fit a phone-sized viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.initialise();

    await tester.pumpWidget(HarvestIqApp(state: state));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 800));
    await _settle(tester);

    expect(tester.takeException(), isNull, reason: 'onboarding layout');
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await _settle(tester);
    expect(tester.takeException(), isNull, reason: 'sign in layout');
    await tester.ensureVisible(find.text('Explore a demo farm'));
    await tester.tap(find.text('Explore a demo farm'));
    await _settle(tester, 18);

    expect(find.text('Every plot has potential.'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'dashboard layout');

    await tester.tap(find.text('Calculate'));
    await _settle(tester, 15);
    expect(find.byType(CalculatorScreen), findsOneWidget);
  });

  testWidgets('sign up creates a local account and shows empty states', (tester) async {
    SharedPreferences.setMockInitialValues({'harvestiq.settings.v1': '{"seenOnboarding": true}'});
    final state = AppState();
    await state.initialise();

    await tester.pumpWidget(HarvestIqApp(state: state));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 800));
    await _settle(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.ensureVisible(find.text('New to HARVESTIQ? Create an account.'));
    await tester.tap(find.text('New to HARVESTIQ? Create an account.'));
    await _settle(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'Aline Uwase');
    await tester.enterText(find.byType(TextFormField).at(1), 'aline@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'strongpassphrase');
    await tester.enterText(find.byType(TextFormField).at(3), 'strongpassphrase');
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await _settle(tester, 18);

    expect(find.text('Every plot has potential.'), findsOneWidget);
    await _reveal(tester, find.text('Nothing scheduled yet'));
    expect(find.text('Nothing scheduled yet').hitTestable(), findsOneWidget);

    await tester.tap(find.text('My Plots'));
    await _settle(tester, 12);
    expect(find.text('No plots yet'), findsOneWidget);
  });
}
