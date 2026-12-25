<div align="center">

# VELORA (فيلورا)

### Modern Luxury Flutter E-Commerce Application

**Feature-First Clean Architecture • Firebase Auth & Cloud Firestore • BLoC / Cubit • `go_router` • Material 3 Light & Dark • Bilingual EN/AR (RTL) • Offline-First • 29 Automated Tests • GitHub Actions CI**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Backend-Firebase%20Auth%20%26%20Firestore-FFCA28?style=flat-square&logo=firebase&logoColor=black)](https://firebase.google.com)
[![State Management](https://img.shields.io/badge/State-BLoC%20%2F%20Cubit-1C1917?style=flat-square)](https://bloclibrary.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20Feature--First-A16207?style=flat-square)](#architecture)
[![Tests](https://img.shields.io/badge/Tests-29%20Passing-15803D?style=flat-square)](#testing--ci)

</div>

---

## App Showcase

### Core Experience — Light Mode, Dark Mode, Arabic (RTL) & Product Details

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/home-light.png" alt="Velora Home Light Mode" width="210" /><br />
      <b>Home (Light Mode)</b>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/home-dark.png" alt="Velora Home Dark Mode" width="210" /><br />
      <b>Home (Dark Mode)</b>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/home-arabic-rtl.png" alt="Velora Home Arabic RTL" width="210" /><br />
      <b>Arabic (RTL)</b>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/product-details.png" alt="Velora Product Details" width="210" /><br />
      <b>Product Details</b>
    </td>
  </tr>
</table>

### Conversion & Order Lifecycle — Smart Cart, Checkout, Compare & Order Tracking

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/smart-cart.png" alt="Velora Smart Cart" width="210" /><br />
      <b>Smart Cart + Free Shipping</b>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/checkout-stripe.png" alt="Velora Checkout" width="210" /><br />
      <b>Checkout & Saved Addresses</b>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/compare-products.png" alt="Velora Compare Products" width="210" /><br />
      <b>Compare Products Matrix</b>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/orders-tracking.png" alt="Velora Orders History and Tracking" width="210" /><br />
      <b>Orders History & Tracking</b>
    </td>
  </tr>
</table>

---

## Key Features

### Design System & UX Polish
- **Custom Luxury Identity (`design-system/velora/MASTER.md`):** Obsidian (`#1C1917`), Warm Alabaster (`#FAFAF9`), and Burnished Gold (`#A16207` / `#D4A017` dark) with Liquid Glass floating navigation.
- **Persistent Light & Dark Themes:** Material 3 `ThemeExtension` semantic tokens (`VeloraThemeExtension`) persisted via `SettingsCubit`.
- **True Bilingual i18n & RTL:** Full English (LTR) & Arabic (RTL) localization using `flutter_localizations` + `.arb` files (`Cormorant` + `Montserrat` for EN, `Cairo` for AR).
- **Guest Mode First:** Users browse the full catalog immediately on launch, with a contextual sign-in sheet only when triggering protected actions (Cart, Wishlist, Checkout, Orders).
- **Fluid Feedback:** Shimmer loading skeletons, Hero image transitions, Free Shipping progress bar, and Swipe-to-Delete with **Undo** in Cart.

### Full Firebase-Backed E-Commerce Flows
- **Firebase Authentication:** Sign In, Sign Up, Guest Mode, Password Reset Email (`sendPasswordResetEmail`), and Change Password with re-authentication.
- **Cloud Firestore Catalog & Auto-Seeder:** Curated categories, subcategories, brands, and products auto-seeded on first launch (`FirestoreSeeder`), with pagination, debounced search + Search History, Filter & Sort bottom sheet (price range, sort by popularity/price/rating), real Subcategory filtering, Recently Viewed products, Similar Products rail, and deep-link sharing.
- **Per-User Cart, Wishlist & Saved Addresses:** Stored under `users/{uid}/{cart,wishlist,addresses}` with optimistic Wishlist rollback, atomic `WriteBatch` order creation & cart clearing, and dual Cash on Delivery / Card checkout options.
- **Orders History & Delivery Stepper:** Fetches user-scoped orders from Firestore `orders` collection with Paid/COD and Delivered/In-Transit badges plus a visual delivery progress bar.
- **Compare Products Matrix:** Select up to 3 products side-by-side with automatic **Best Price** and **Top Rated** highlights and one-tap Add to Cart.

---

## Security & Engineering Practices

| Area | Implementation |
|------|----------------|
| **Firestore Security Rules** | Version-controlled [`firestore.rules`](firestore.rules): public catalog reads (Guest Mode) with strict `request.auth.uid == uid` isolation on `users/**` and `orders`. |
| **Secure Session Storage** | Auth session persisted in encrypted storage (`flutter_secure_storage`) via `SecureSessionManager`, never in plaintext `SharedPreferences`. |
| **Zero Committed Secrets** | Platform Firebase config files are git-ignored; CI uses [`lib/firebase_options.example.dart`](lib/firebase_options.example.dart). |
| **Offline Resilience** | TTL-based JSON read-through caching (`CacheManager`) for Categories, Brands, and Catalog + live `ConnectivityCubit` offline banner. |
| **Clean Separation** | Zero UI calls (`SnackBar`/`Navigator`) inside Cubits/BLoCs; one-shot feedback emitted via `Equatable` states and handled in `BlocListener`. |
| **Server-First Profile Sync** | Profile edits persist locally only after Firestore & FirebaseAuth confirmation. |

---

## Architecture

```mermaid
flowchart LR
  UI[Presentation: Screens & Widgets] --> BLoC[BLoC / Cubit + Equatable States]
  BLoC --> Repo[Domain: Abstract Repositories]
  Repo --> Impl[Data: Firebase Repository Implementations]
  Impl --> FB[Firebase Auth & Cloud Firestore]
  Impl --> Cache[Core: CacheManager TTL JSON]
  Impl --> Secure[Core: SecureSessionManager]
```

### Project Structure

```text
lib/
├── core/
│   ├── app_di/          # GetIt abstraction-bound Dependency Injection
│   ├── cache/           # TTL JSON CacheManager, Search History, Recently Viewed
│   ├── connectivity/    # Live offline/online monitor (ConnectivityCubit)
│   ├── firebase/        # FirestoreSeeder for initial catalog bootstrap
│   ├── routes_manager/  # go_router with Guest Mode & /product/:id deep links
│   ├── service/         # SecureSessionManager (flutter_secure_storage)
│   ├── settings/        # Persisted ThemeMode & Locale (EN/AR) cubit
│   ├── theme/           # Velora Material 3 Light & Dark themes + ThemeExtension
│   └── widget/          # VeloraLogo, VeloraProductCard, Shimmer, OfflineBanner
├── l10n/                # app_en.arb, app_ar.arb + generated AppLocalizations
└── features/
    ├── auth/            # Firebase Auth (SignIn, SignUp, Reset, ChangePassword)
    ├── home/            # Curated Home, Hero Banner, Recently Viewed, Brands
    ├── catalog/         # Categories, Subcategories, Paginated Catalog, Filters, Details
    ├── cart/            # Smart Cart + Free Shipping Bar + Undoable Delete
    ├── wishlist/        # Optimistic Wishlist with error rollback
    ├── addresses/       # Saved Addresses Book (CRUD)
    ├── checkout/        # Checkout with Saved Addresses + COD / Card
    ├── orders/          # Orders History & Visual Delivery Stepper
    ├── compare/         # Side-by-Side Product Comparison (up to 3 items)
    └── profile/         # Account, Server-First Update, Theme & Language Switches
```

---

## Testing & CI

Automated tests cover core security/caching, BLoC/Cubit state management, Firestore repositories, and localized widget rendering:

- **Core Tests:** `CacheManager` (TTL expiry, corrupted JSON fallback, history caps), `SecureSessionManager` (encrypted storage isolation, JWT parsing, `401` logout stream), `SettingsCubit` (theme/locale persistence).
- **Feature BLoC/Cubit Tests:** `AuthBloc`, `CatalogCubit` (pagination append & filter reset), `CartCubit` (free shipping math, undoable delete), `WishlistCubit` (optimistic rollback), `CompareCubit` (max 3 cap & winner badges).
- **Firebase Integration Tests (`fake_cloud_firestore`):** Auto-seeding & filtered catalog queries, atomic Cart → Order checkout flow, and Addresses CRUD.
- **Widget Tests:** Velora wordmark & Arabic RTL localization rendering.
- **GitHub Actions CI (`.github/workflows/ci.yml`):** Automatically runs `flutter pub get`, `flutter gen-l10n`, `flutter analyze`, and `flutter test --coverage` on every push and pull request.

---

## Getting Started

```bash
# 1. Install dependencies
flutter pub get

# 2. Configure your Firebase project (generates lib/firebase_options.dart)
flutterfire configure

# 3. Generate English & Arabic localizations
flutter gen-l10n

# 4. Run static analysis & tests
flutter analyze --no-fatal-infos
flutter test

# 5. Run the app
flutter run
```
