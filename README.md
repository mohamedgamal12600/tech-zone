# TechZone — Flutter Electronics Store

A complete electronics store application built with **Flutter** and **Material 3** that works **100% offline** out of the box: no Firebase, no API keys, and no external setup required. Accounts, orders, favorites, and preferences are all persisted locally on the device.

![Home Screen](screenshots/05_home_light.png)

---

## App Overview

TechZone is an electronics storefront featuring gaming consoles, laptops, smartphones, headphones, tablets, and accessories (35 products across 6 categories). Users can create an account, browse products, search and compare two devices side by side, add items to the cart, and complete an order — all without an internet connection or backend server.

This version is designed so anyone opening the repository can run it immediately with `flutter pub get` and `flutter run`.

## Screens

| # | Screen | File | Features |
|---|--------|------|----------|
| 1 | Splash | `lib/screens/onboarding/splash_screen.dart` | Animated logo (fade + rise) and saved session restoration |
| 2 | Onboarding | `lib/screens/onboarding/onboarding_screen.dart` | 3 intro pages with `PageView` and dot indicator, persisted after viewing |
| 3 | Login | `lib/screens/auth/login_screen.dart` | Local sign-in with field validation and clear error messages |
| 4 | Sign Up | `lib/screens/auth/create_account_screen.dart` | Account creation (name + email + password + confirmation) |
| 5 | Home | `lib/screens/home/home_screen.dart` | Categories + instant search + product carousel + bottom navigation bar |
| 6 | Settings | `lib/screens/settings/settings_screen.dart` | Dark mode, notifications, language, account, about app, clear data |
| 7 | Profile | `lib/screens/profile/profile_screen.dart` | User info, name editing, and shortcuts to orders, favorites, and settings |
| + | Cart / Checkout / Orders | `lib/screens/cart`, `checkout`, `orders` | Cart with quantity controls, checkout with shipping & payment method, and order history |
| + | Search / Compare / Favorites / Categories / Product details | `lib/screens/...` | Advanced search, 2-device comparison, favorites, and product details |

### Screenshots

| Screen | Light | Dark |
|--------|-------|------|
| Home | ![](screenshots/05_home_light.png) | ![](screenshots/06_home_dark.png) |
| Settings | ![](screenshots/07_settings_light.png) | ![](screenshots/08_settings_dark.png) |

Additional screenshots are available in [`screenshots/`](screenshots): splash, onboarding, login, sign up, user profile, and Arabic settings.

## Visual Identity

The UI is custom-designed from scratch for this app:

- **Custom Palette:** Mint green (`#0F9D85` light / `#3BD9B4` dark) on paper or graphite surfaces, paired with purple accent details.
- **Dual Theme:** Light (Paper) and Dark (Graphite), each with a full dedicated palette rather than simple color inversion — switchable from Settings and persisted locally.
- **Typography:** `Sora` for headings and `Manrope` for body text, with `IBM Plex Sans Arabic` as fallback for Arabic copy. All fonts are bundled in `assets/fonts/` (no runtime font downloads).
- **Consistent Components:** Cards with 22px radius and subtle borders, 14px radius buttons, app bar with bottom divider, colored brand chips, neutral product image containers, and a floating bottom navigation bar with a colored active indicator.
- **Polish:** Soft shadow under the navigation bar, 220ms transitions on selected items, and a fade + rise entrance animation on the splash screen.

## Getting Started

Requirements: Flutter 3.27 or newer (tested on Flutter 3.50.3 stable / Dart 3.14).

```bash
flutter pub get
flutter run
```

Or run on web:

```bash
flutter run -d chrome
# or build a release bundle
flutter build web --release
```

Build an Android APK:

```bash
flutter build apk --release
```

**No extra setup required:** no Firebase, no `google-services.json`, no API keys, and no internet connection needed.

### Tests

```bash
flutter analyze          # Static analysis
flutter test             # 9 tests: local auth, order storage, app boot, and golden screenshots
```

`test/screenshots_test.dart` renders all screens with bundled fonts and writes images to `screenshots/`:

```bash
flutter test test/screenshots_test.dart --update-goldens
```

## Project Structure

```
lib/
  main.dart                      # App entry point: prefs + session + Providers + router
  core/
    constants/app_assets.dart    # Product image asset paths
    l10n/app_localizations.dart  # Localization layer (English/Arabic) + context.tr()
    services/
      auth_service.dart          # Local auth (shared_preferences + salted SHA-256)
      order_storage_service.dart # Per-user local order persistence
    state/
      auth_model.dart            # Provider for AuthService
      cart_model.dart            # Shopping cart (ChangeNotifier)
      favorites_model.dart       # Favorites state
      orders_model.dart          # Orders state
      settings_model.dart        # Dark mode, notifications, language
    theme/
      app_colors.dart            # Light/Dark palettes + AppRadius
      app_theme.dart             # ThemeData for both modes: typography, buttons, cards, inputs
    utils/price_formatter.dart   # EGP price formatting
  models/
    app_user.dart                # Local user model (uid, email, displayName, createdAt)
    product.dart, brand.dart, category.dart, cart_item.dart, order.dart
  data/
    products.dart                # 35 products with images
    brands.dart, categories.dart
  screens/
    auth/            # auth_gate, login, create_account
    onboarding/      # splash, onboarding
    home/            # home
    settings/        # settings
    profile/         # profile
    cart/ checkout/ orders/ search/ favorites/ compare/ products/ categories/
  widgets/
    brand_mark.dart              # TechZone logo
    app_bottom_bar.dart          # Floating bottom navigation bar
    product_card.dart            # Product card
    category_tabs.dart, color_dot.dart
assets/
  images/                        # 35 product images
  fonts/                         # Sora, Manrope, IBM Plex Sans Arabic
screenshots/                     # App screenshots
test/
  auth_and_orders_test.dart      # Local storage unit tests
  app_smoke_test.dart            # App boot smoke test
  screenshots_test.dart          # Golden screenshot generator
```

## Local Storage (No Firebase)

| Data | Storage Key |
|------|-------------|
| Accounts (email + password hash + name + createdAt) | `SharedPreferences` key `tz.auth.users` |
| Active session | `tz.auth.session` |
| Orders | `tz.orders.<uid>` |
| Preferences (dark mode, notifications, language, onboarding) | `tz.settings.*` |

Passwords are stored as **salted SHA-256** hashes rather than plaintext. The `AuthService` and `OrderStorageService` interfaces match the original API shape (`currentUser`, `authStateChanges`, `signInWithEmailAndPassword`, `fetchOrders`, `createOrder`, etc.) so screens and state models remain cleanly decoupled.

## Notes & Known Limitations

- **Password reset** requires an email delivery backend and is unavailable in the offline version; the screen informs the user clearly instead of showing a misleading confirmation.
- **Notifications** are an in-app preference (controlling snackbar feedback such as "Added to cart") — push notifications are omitted since they require a server and `google-services.json`.
- **Localization:** Full English/Arabic translation with RTL support is implemented on the core screens (Splash, Onboarding, Login, Sign Up, Home, Profile, Settings); secondary screens default to English when no translation key is defined.
- **Sample Data:** Products and prices in `lib/data/products.dart` are demo data for display purposes.
