// screenshots_test.dart
//
// Renders the main screens with the real bundled fonts and writes PNGs into
// `screenshots/`, which the README links to. Run with:
//
//   flutter test test/screenshots_test.dart --update-goldens
//
// It doubles as a smoke test: every screen below is built and laid out, so a
// layout overflow or a missing asset fails the run.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:teachzone/core/l10n/app_localizations.dart';
import 'package:teachzone/core/services/auth_service.dart';
import 'package:teachzone/core/state/auth_model.dart';
import 'package:teachzone/core/state/cart_model.dart';
import 'package:teachzone/core/state/favorites_model.dart';
import 'package:teachzone/core/state/orders_model.dart';
import 'package:teachzone/core/state/settings_model.dart';
import 'package:teachzone/core/theme/app_colors.dart';
import 'package:teachzone/core/theme/app_theme.dart';
import 'package:teachzone/data/products.dart';
import 'package:teachzone/screens/auth/create_account_screen.dart';
import 'package:teachzone/screens/auth/login_screen.dart';
import 'package:teachzone/screens/home/home_screen.dart';
import 'package:teachzone/screens/onboarding/onboarding_screen.dart';
import 'package:teachzone/screens/onboarding/splash_screen.dart';
import 'package:teachzone/screens/profile/profile_screen.dart';
import 'package:teachzone/screens/settings/settings_screen.dart';

const _shotDir = '../screenshots';

Future<void> _loadIconFont() async {
  // The Material Icons font is not part of the test asset bundle, so load it
  // from the Flutter SDK that is running the test.
  final candidates = <String>[
    'fonts/MaterialIcons-Regular.otf',
    '${Platform.environment['FLUTTER_ROOT'] ?? ''}'
        '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '${File(Platform.resolvedExecutable).parent.parent.parent.parent.path}'
        '/material_fonts/MaterialIcons-Regular.otf',
  ];

  for (final path in candidates) {
    try {
      final loader = FontLoader('MaterialIcons');
      if (path.startsWith('fonts/')) {
        loader.addFont(rootBundle.load(path));
      } else {
        final file = File(path);
        if (!file.existsSync()) continue;
        final bytes = await file.readAsBytes();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
      return;
    } catch (_) {
      continue;
    }
  }
}

Future<void> _loadFonts() async {
  final families = <String, List<String>>{
    'Sora': ['Sora-400', 'Sora-600', 'Sora-700'],
    'Manrope': ['Manrope-400', 'Manrope-500', 'Manrope-600', 'Manrope-700'],
    'IBMPlexSansArabic': [
      'IBMPlexSansArabic-400',
      'IBMPlexSansArabic-500',
      'IBMPlexSansArabic-600',
      'IBMPlexSansArabic-700',
    ],
  };

  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final file in entry.value) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    Directory(_shotDir).createSync(recursive: true);
    await _loadFonts();
    await _loadIconFont();
    SharedPreferences.setMockInitialValues({});
    await AuthService.instance.init();
  });

  testWidgets('capture app screens', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsModel(prefs);
    final cart = CartModel();
    final favorites = FavoritesModel();

    Widget app(Widget home, {ThemeData? theme, Locale locale = const Locale('en')}) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsModel>.value(value: settings),
          ChangeNotifierProvider(create: (_) => AuthModel()),
          ChangeNotifierProvider<CartModel>.value(value: cart),
          ChangeNotifierProvider<FavoritesModel>.value(value: favorites),
          ChangeNotifierProvider(create: (_) => OrdersModel()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme ?? AppTheme.light,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: home,
        ),
      );
    }

    Future<void> shoot(String name, Widget home, {bool dark = false, Locale locale = const Locale('en')}) async {
      AppColors.use(dark ? AppPalette.dark : AppPalette.light);
      await tester.pumpWidget(app(home, theme: dark ? AppTheme.dark : AppTheme.light, locale: locale));
      // Let async images and the first frame settle.
      await tester.runAsync(() async {
        for (final p in products.take(4)) {
          await precacheImage(AssetImage(p.image), tester.element(find.byType(MaterialApp)));
        }
      });
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump(const Duration(milliseconds: 400));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_shotDir/$name.png'),
      );
    }

    // Signed out screens.
    await shoot('01_splash', const SplashScreen());
    await shoot('02_onboarding', const OnboardingScreen());
    await shoot('03_login', const LoginScreen());
    await shoot('04_sign_up', const CreateAccountScreen());

    // Create a local account so the signed-in screens have real data.
    await AuthService.instance.createUserWithEmailAndPassword(
      'mohamed@techzone.dev',
      'techzone123',
      'Mohamed Khalifa',
    );
    cart.add(products[4]);
    cart.add(products[12]);
    favorites.toggle(products[7].id);

    await shoot('05_home_light', const HomeScreen());
    await shoot('06_home_dark', const HomeScreen(), dark: true);
    await shoot('07_settings_light', const SettingsScreen());
    await shoot('08_settings_dark', const SettingsScreen(), dark: true);
    await shoot('09_profile_light', const ProfileScreen());
    await shoot('10_settings_arabic', const SettingsScreen(), locale: const Locale('ar'));
  });
}
