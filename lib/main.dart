// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/l10n/app_localizations.dart';
import 'core/services/auth_service.dart';
import 'core/state/auth_model.dart';
import 'core/state/cart_model.dart';
import 'core/state/favorites_model.dart';
import 'core/state/orders_model.dart';
import 'core/state/settings_model.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'models/product.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/auth/create_account_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/categories/categories_screen.dart';
import 'screens/checkout/checkout_screen.dart';
import 'screens/compare/compare_screen.dart';
import 'screens/favorites/favorites_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/orders/orders_screen.dart';
import 'screens/products/product_details_screen.dart';
import 'screens/products/products_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/search/search_screen.dart';
import 'screens/settings/settings_screen.dart';

/// Boots the app: loads local preferences and the stored session, then runs the
/// widget tree. No backend, no network and no external configuration needed.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await AuthService.instance.init();
  runApp(TechZoneApp(prefs: prefs));
}

class TechZoneApp extends StatelessWidget {
  const TechZoneApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsModel(prefs)),
        ChangeNotifierProvider(create: (_) => AuthModel()),
        ChangeNotifierProvider(create: (_) => CartModel()),
        ChangeNotifierProvider(create: (_) => FavoritesModel()),
        ChangeNotifierProvider(create: (_) => OrdersModel()),
      ],
      child: Consumer<SettingsModel>(
        builder: (context, settings, _) {
          // Keep the direct colour accessors in sync with the active mode.
          AppColors.use(
            settings.isDarkMode ? AppPalette.dark : AppPalette.light,
          );

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'TechZone',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            initialRoute: '/',
            routes: {
              '/': (_) => const AuthGate(),
              '/onboarding': (_) => const OnboardingScreen(),
              '/home': (_) => const HomeScreen(),
              '/login': (_) => const LoginScreen(),
              '/create_account': (_) => const CreateAccountScreen(),
              '/categories': (_) => const CategoriesScreen(),
              '/products': (_) => const ProductsScreen(),
              '/search': (_) => const SearchScreen(),
              '/favorites': (_) => const FavoritesScreen(),
              '/compare_products': (_) => const CompareProductsScreen(),
              '/cart': (_) => const CartScreen(),
              '/checkout': (_) => const CheckoutScreen(),
              '/orders': (_) => const OrdersScreen(),
              '/profile': (_) => const ProfileScreen(),
              '/settings': (_) => const SettingsScreen(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/product_details') {
                final product = settings.arguments as Product;
                return MaterialPageRoute(
                  builder: (_) => ProductDetailsScreen(product: product),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
