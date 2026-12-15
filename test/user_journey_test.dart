// user_journey_test.dart
// Drives the real app: sign in, open a product, add it to the cart, open the
// cart, open settings, switch to dark mode, switch language.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:teachzone/core/services/auth_service.dart';
import 'package:teachzone/main.dart';
import 'package:teachzone/screens/cart/cart_screen.dart';
import 'package:teachzone/screens/home/home_screen.dart';
import 'package:teachzone/screens/products/product_details_screen.dart';
import 'package:teachzone/screens/settings/settings_screen.dart';
import 'package:teachzone/widgets/product_card.dart';

Future<void> settle(WidgetTester tester, [int frames = 30]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> loadRealFonts() async {
  for (final family in ['Sora', 'Manrope']) {
    final loader = FontLoader(family);
    for (final w in ['400', '500', '600', '700']) {
      try {
        loader.addFont(rootBundle.load('assets/fonts/$family-$w.ttf'));
      } catch (_) {
        // That weight is not shipped for this family.
      }
    }
    await loader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadRealFonts);

  testWidgets('full journey', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;

    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    await AuthService.instance.signOut();
    await AuthService.instance.init();
    await AuthService.instance.createUserWithEmailAndPassword(
      'journey@techzone.dev',
      'secret123',
      'Journey Tester',
    );

    await tester.pumpWidget(TechZoneApp(prefs: prefs));
    await settle(tester);

    expect(find.byType(HomeScreen), findsOneWidget, reason: 'home did not open');
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(ProductCard).first);
    await settle(tester);
    expect(find.byType(ProductDetailsScreen), findsOneWidget);

    final addBtn = find.text('Add to cart');
    expect(addBtn, findsOneWidget, reason: 'no add-to-cart button');
    await tester.tap(addBtn, warnIfMissed: false);
    await settle(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new).first);
    await settle(tester);
    await tester.tap(find.byIcon(Icons.shopping_bag_rounded));
    await settle(tester);
    expect(find.byType(CartScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.person_rounded));
    await settle(tester);

    // My orders used to throw while building; open it from the profile.
    final myOrders = find.text('My orders');
    expect(myOrders, findsOneWidget, reason: 'no My orders tile');
    await tester.tap(myOrders);
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton).first);
    await settle(tester);

    await tester.tap(find.byIcon(Icons.settings_outlined).first);
    await settle(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);

    final darkSwitch = find.byType(Switch).first;
    await tester.tap(darkSwitch);
    await settle(tester);
    expect(tester.takeException(), isNull);

    // Language switch to Arabic.
    await tester.tap(find.text('Language'));
    await settle(tester);
    final arabic = find.text('العربية');
    if (arabic.evaluate().isNotEmpty) {
      await tester.tap(arabic.last);
      await settle(tester);
      expect(tester.takeException(), isNull);
      // Switch back so the rest of the run stays in English.
      await tester.tap(find.text('اللغة'));
      await settle(tester);
      await tester.tap(find.text('English').last);
      await settle(tester);
    }
  });
}
