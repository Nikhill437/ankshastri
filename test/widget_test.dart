import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ankshastri/core/locator.dart';
import 'package:ankshastri/main.dart';
import 'package:ankshastri/screens/login_screen.dart';
import 'package:ankshastri/screens/splash_screen.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Locator.init();
  });

  setUp(() => Locator.tokenStorage.clear());

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  testWidgets('Splash screen shows the logo', (tester) async {
    await tester.pumpWidget(const AnkshastryApp());
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
    expect(find.text('NUMEROLOGY · ASTROLOGY'), findsOneWidget);
  });

  testWidgets('Splash advances to Login when signed out', (tester) async {
    await tester.pumpWidget(const AnkshastryApp());
    await settle(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('Splash advances to the dashboard when a token is stored',
      (tester) async {
    await Locator.tokenStorage.saveSession(
      response: const {
        'user': {'name': 'Kiran Malve'},
        'accessToken': 'jwt-123',
      },
      accessToken: 'jwt-123',
    );

    await tester.pumpWidget(const AnkshastryApp());
    await settle(tester);

    expect(find.text('Premium Plan'), findsOneWidget);
  });
}
