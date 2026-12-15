// app_localizations.dart
// A small, dependency-free localization layer (English + Arabic).
//
// The app's main shell (splash, onboarding, auth, home, profile, settings and
// the bottom navigation) is translated. Any missing key falls back to English,
// so new screens can be added without touching this file.

import 'package:flutter/material.dart';

class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [Locale('en'), Locale('ar')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      const AppLocalizations(Locale('en'));

  bool get isArabic => locale.languageCode == 'ar';

  /// Looks up [key] for the active language, falling back to English.
  String tr(String key) =>
      _values[locale.languageCode]?[key] ?? _values['en']![key] ?? key;

  static const Map<String, Map<String, String>> _values = {
    'en': {
      // Navigation
      'nav.home': 'Home',
      'nav.cart': 'Cart',
      'nav.profile': 'Profile',
      // Splash
      'splash.tagline': 'Electronics, curated.',
      // Onboarding
      'onboarding.skip': 'Skip',
      'onboarding.next': 'Next',
      'onboarding.start': 'Get started',
      'onboarding.1.title': 'Next-gen electronics',
      'onboarding.1.body':
          'Consoles, laptops, phones and accessories, picked for people who care about specs.',
      'onboarding.2.title': 'Compare before you buy',
      'onboarding.2.body':
          'Put two devices side by side and check processor, memory, display and battery.',
      'onboarding.3.title': 'Delivered to your door',
      'onboarding.3.body':
          'Track every order from the app. Delivery is free on orders over EGP 2,000.',
      // Auth
      'auth.welcomeBack': 'Welcome back',
      'auth.loginSubtitle': 'Sign in to your TechZone account',
      'auth.email': 'Email',
      'auth.password': 'Password',
      'auth.fullName': 'Full name',
      'auth.confirmPassword': 'Confirm password',
      'auth.forgotPassword': 'Forgot password?',
      'auth.signIn': 'Sign in',
      'auth.signUp': 'Sign up',
      'auth.guest': 'Continue as guest',
      'auth.noAccount': "Don't have an account?",
      'auth.haveAccount': 'Already have an account?',
      'auth.createTitle': 'Create account',
      'auth.createSubtitle': 'Join TechZone today',
      'auth.createAction': 'Create account',
      // Home
      'home.categories': 'Categories',
      'home.searchHint': 'Search products...',
      'home.allCategories': 'All categories',
      'home.compare': 'Compare products',
      'home.favorites': 'Favorites',
      'home.empty': 'No products found',
      'home.added': 'added to cart',
      // Profile
      'profile.title': 'Profile',
      'profile.account': 'Account',
      'profile.security': 'Security',
      'profile.edit': 'Edit profile',
      'profile.orders': 'My orders',
      'profile.favorites': 'My favorites',
      'profile.settings': 'Settings',
      'profile.resetPassword': 'Reset password',
      'profile.signOut': 'Sign out',
      'profile.notSignedIn': 'You are not signed in',
      'profile.noName': 'No name set',
      'profile.memberSince': 'Member since',
      'profile.editTitle': 'Edit name',
      // Settings
      'settings.title': 'Settings',
      'settings.preferences': 'Preferences',
      'settings.darkMode': 'Dark mode',
      'settings.darkModeOn': 'Graphite theme is on',
      'settings.darkModeOff': 'Paper theme is on',
      'settings.notifications': 'Notifications',
      'settings.notificationsSub': 'Order updates and offers inside the app',
      'settings.language': 'Language',
      'settings.languageSub': 'Core screens are translated',
      'settings.account': 'Account',
      'settings.about': 'About TechZone',
      'settings.aboutSub': 'Version, build and licences',
      'settings.appearance': 'Appearance',
      'settings.resetHint': 'Clear the local demo data',
      'settings.resetData': 'Reset local data',
      'settings.resetTitle': 'Reset local data?',
      'settings.resetBody':
          'This removes the saved accounts, orders and preferences on this device.',
      'settings.notificationsOn': 'In-app notifications are on',
      'settings.notificationsOff': 'In-app notifications are off',
      // About
      'about.title': 'About TechZone',
      'about.body':
          'TechZone is a Flutter demo store for electronics. It runs fully offline: accounts, favourites, the cart and orders are stored on the device.',
      'about.version': 'Version',
      'about.builtWith': 'Built with Flutter and Material 3',
      // Common
      'common.cancel': 'Cancel',
      'common.save': 'Save',
      'common.close': 'Close',
      'common.ok': 'OK',
      'common.reset': 'Reset',
    },
    'ar': {
      // Navigation
      'nav.home': 'الرئيسية',
      'nav.cart': 'السلة',
      'nav.profile': 'حسابي',
      // Splash
      'splash.tagline': 'إلكترونيات مختارة بعناية.',
      // Onboarding
      'onboarding.skip': 'تخطي',
      'onboarding.next': 'التالي',
      'onboarding.start': 'ابدأ الآن',
      'onboarding.1.title': 'إلكترونيات الجيل الجديد',
      'onboarding.1.body':
          'أجهزة ألعاب ولابتوبات وموبايلات وإكسسوارات، مختارة لمن يهتم بالمواصفات.',
      'onboarding.2.title': 'قارن قبل ما تشتري',
      'onboarding.2.body':
          'ضيف جهازين جنب بعض وقارن المعالج والذاكرة والشاشة والبطارية.',
      'onboarding.3.title': 'التوصيل لحد باب البيت',
      'onboarding.3.body':
          'تابع كل طلب من التطبيق. التوصيل مجاني للطلبات فوق ٢٠٠٠ جنيه.',
      // Auth
      'auth.welcomeBack': 'أهلاً بيك تاني',
      'auth.loginSubtitle': 'ادخل على حسابك في TechZone',
      'auth.email': 'البريد الإلكتروني',
      'auth.password': 'كلمة السر',
      'auth.fullName': 'الاسم بالكامل',
      'auth.confirmPassword': 'تأكيد كلمة السر',
      'auth.forgotPassword': 'نسيت كلمة السر؟',
      'auth.signIn': 'تسجيل الدخول',
      'auth.signUp': 'إنشاء حساب',
      'auth.guest': 'الدخول كزائر',
      'auth.noAccount': 'معندكش حساب؟',
      'auth.haveAccount': 'عندك حساب بالفعل؟',
      'auth.createTitle': 'إنشاء حساب',
      'auth.createSubtitle': 'انضم لـ TechZone النهاردة',
      'auth.createAction': 'إنشاء الحساب',
      // Home
      'home.categories': 'الأقسام',
      'home.searchHint': 'ابحث عن منتج...',
      'home.allCategories': 'كل الأقسام',
      'home.compare': 'مقارنة المنتجات',
      'home.favorites': 'المفضلة',
      'home.empty': 'مفيش منتجات مطابقة',
      'home.added': 'اتضاف للسلة',
      // Profile
      'profile.title': 'حسابي',
      'profile.account': 'الحساب',
      'profile.security': 'الأمان',
      'profile.edit': 'تعديل البيانات',
      'profile.orders': 'طلباتي',
      'profile.favorites': 'المفضلة',
      'profile.settings': 'الإعدادات',
      'profile.resetPassword': 'إعادة تعيين كلمة السر',
      'profile.signOut': 'تسجيل الخروج',
      'profile.notSignedIn': 'انت مش مسجل دخول',
      'profile.noName': 'مفيش اسم',
      'profile.memberSince': 'عضو من',
      'profile.editTitle': 'تعديل الاسم',
      // Settings
      'settings.title': 'الإعدادات',
      'settings.preferences': 'التفضيلات',
      'settings.darkMode': 'الوضع الليلي',
      'settings.darkModeOn': 'المظهر الداكن شغال',
      'settings.darkModeOff': 'المظهر الفاتح شغال',
      'settings.notifications': 'الإشعارات',
      'settings.notificationsSub': 'تنبيهات الطلبات والعروض جوه التطبيق',
      'settings.language': 'اللغة',
      'settings.languageSub': 'الشاشات الأساسية مترجمة',
      'settings.account': 'الحساب',
      'settings.about': 'عن TechZone',
      'settings.aboutSub': 'الإصدار والبناء والتراخيص',
      'settings.appearance': 'المظهر',
      'settings.resetHint': 'امسح بيانات النسخة التجريبية المحلية',
      'settings.resetData': 'مسح البيانات المحلية',
      'settings.resetTitle': 'مسح البيانات المحلية؟',
      'settings.resetBody':
          'ده هيمسح الحسابات المحفوظة والطلبات والتفضيلات على الجهاز.',
      'settings.notificationsOn': 'الإشعارات شغالة',
      'settings.notificationsOff': 'الإشعارات متوقفة',
      // About
      'about.title': 'عن TechZone',
      'about.body':
          'TechZone تطبيق متجر إلكترونيات معمول بـ Flutter. بيعمل أوفلاين بالكامل: الحسابات والمفضلة والسلة والطلبات كلها محفوظة على الجهاز.',
      'about.version': 'الإصدار',
      'about.builtWith': 'معمول بـ Flutter و Material 3',
      // Common
      'common.cancel': 'إلغاء',
      'common.save': 'حفظ',
      'common.close': 'إغلاق',
      'common.ok': 'تم',
      'common.reset': 'مسح',
    },
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales.any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

/// `context.tr('key')` shortcut.
extension AppLocalizationX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String tr(String key) => AppLocalizations.of(this).tr(key);
}
