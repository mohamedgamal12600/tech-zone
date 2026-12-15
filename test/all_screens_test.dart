// all_screens_test.dart
// Opens every screen once and asserts nothing throws while building.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:teachzone/core/services/auth_service.dart';
import 'package:teachzone/core/state/auth_model.dart';
import 'package:teachzone/core/state/cart_model.dart';
import 'package:teachzone/core/state/favorites_model.dart';
import 'package:teachzone/core/state/orders_model.dart';
import 'package:teachzone/core/state/settings_model.dart';
import 'package:teachzone/data/products.dart';
import 'package:teachzone/screens/auth/create_account_screen.dart';
import 'package:teachzone/screens/auth/login_screen.dart';
import 'package:teachzone/screens/cart/cart_screen.dart';
import 'package:teachzone/screens/categories/categories_screen.dart';
import 'package:teachzone/screens/checkout/checkout_screen.dart';
import 'package:teachzone/screens/compare/compare_screen.dart';
import 'package:teachzone/screens/favorites/favorites_screen.dart';
import 'package:teachzone/screens/home/home_screen.dart';
import 'package:teachzone/screens/onboarding/onboarding_screen.dart';
import 'package:teachzone/screens/onboarding/splash_screen.dart';
import 'package:teachzone/screens/orders/orders_screen.dart';
import 'package:teachzone/screens/products/product_details_screen.dart';
import 'package:teachzone/screens/products/products_screen.dart';
import 'package:teachzone/screens/profile/profile_screen.dart';
import 'package:teachzone/screens/search/search_screen.dart';
import 'package:teachzone/screens/settings/settings_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    prefs = await SharedPreferences.getInstance();
    await AuthService.instance.signOut();
    await AuthService.instance.init();
    await AuthService.instance.createUserWithEmailAndPassword(
      'screens@techzone.dev',
      'secret123',
      'Screens Tester',
    );
  });

  final screens = <String, Widget Function()>{
    'splash': () => const SplashScreen(),
    'onboarding': () => const OnboardingScreen(),
    'login': () => const LoginScreen(),
    'create_account': () => const CreateAccountScreen(),
    'home': () => const HomeScreen(),
    'categories': () => const CategoriesScreen(),
    'products': () => const ProductsScreen(),
    'product_details': () => ProductDetailsScreen(product: products.first),
    'search': () => const SearchScreen(),
    'favorites': () => const FavoritesScreen(),
    'compare': () => const CompareProductsScreen(),
    'cart': () => const CartScreen(),
    'checkout': () => const CheckoutScreen(),
    'orders': () => const OrdersScreen(),
    'profile': () => const ProfileScreen(),
    'settings': () => const SettingsScreen(),
  };

  for (final entry in screens.entries) {
    testWidgets('${entry.key} builds cleanly', (tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => SettingsModel(prefs)),
            ChangeNotifierProvider(create: (_) => AuthModel()),
            ChangeNotifierProvider(create: (_) => CartModel()),
            ChangeNotifierProvider(create: (_) => FavoritesModel()),
            ChangeNotifierProvider(create: (_) => OrdersModel()),
          ],
          child: MaterialApp(home: entry.value()),
        ),
      );
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull,
          reason: '${entry.key} threw while building');
    });
  }
}
