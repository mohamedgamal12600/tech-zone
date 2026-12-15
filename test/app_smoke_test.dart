// app_smoke_test.dart
// Boots the whole app and checks that an offline session leads to the right
// first screen.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:teachzone/core/services/auth_service.dart';
import 'package:teachzone/main.dart';
import 'package:teachzone/screens/auth/login_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('boots to the login screen when signed out', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    await AuthService.instance.signOut();
    await AuthService.instance.init();

    await tester.pumpWidget(TechZoneApp(prefs: prefs));
    // Splash animation (900ms) + the 1.1s minimum splash duration.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
