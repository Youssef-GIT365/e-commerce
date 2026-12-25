<div align="center">

# VELORA (فيلورا)

### Modern Luxury Flutter E-Commerce Application

**Feature-First Clean Architecture • Firebase Auth & Cloud Firestore • BLoC / Cubit • `go_router` • Material 3 Light & Dark • Bilingual EN/AR (RTL) • Offline-First • 30 Automated Tests • GitHub Actions CI**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Backend-Firebase%20Auth%20%26%20Firestore-FFCA28?style=flat-square&logo=firebase&logoColor=black)](https://firebase.google.com)
[![State Management](https://img.shields.io/badge/State-BLoC%20%2F%20Cubit-1C1917?style=flat-square)](https://bloclibrary.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20Feature--First-A16207?style=flat-square)](#architecture)
[![Tests](https://img.shields.io/badge/Tests-30%20Passing-15803D?style=flat-square)](#testing--ci)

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

### Conversion & Standout Features — Smart Cart, Stripe/COD Checkout, Compare & AI Concierge

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/smart-cart.png" alt="Velora Smart Cart" width="210" /><br />
      <b>Smart Cart + Free Shipping</b>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/checkout-stripe.png" alt="Velora Checkout Stripe and COD" width="210" /><br />
      <b>Checkout (Stripe & COD)</b>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/compare-products.png" alt="Velora Compare Products" width="210" /><br />
      <b>Compare Products Matrix</b>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/ai-concierge.png" alt="Velora AI Concierge" width="210" /><br />
      <b>AI Shopping Concierge</b>
    </td>
  </tr>
</table>

> Interactive Design System & Prototype: open [`design-system/velora/ui-ux-preview.html`](design-system/velora/ui-ux-preview.html) in any browser to test Light/Dark mode, EN/AR RTL, and Shimmer/Offline states.

---

## Key Features

### Design System & UX Polish
- **Custom Luxury Identity (`design-system/velora/MASTER.md`):** Obsidian (`#1C1917`), Warm Alabaster (`#FAFAF9`), and Burnished Gold (`#A16207` / `#D4A017` dark) with Liquid Glass floating navigation.
- **Persistent Light & Dark Themes:** Material 3 `ThemeExtension` semantic tokens (`VeloraThemeExtension`) persisted via `SettingsCubit`.
- **True Bilingual i18n & RTL:** Full English (LTR) & Arabic (RTL) localization using `flutter_localizations` + `.arb` files (`Cormorant` + `Montserrat` for EN, `Cairo` for AR).
- **Guest Mode First:** Users browse the entire catalog immediately on launch, with a contextual sign-in sheet only when triggering protected actions (Cart, Wishlist, Checkout, Orders).
- **Fluid Feedback:** Shimmer loading skeletons, Hero image transitions, Free Shipping progress bar, and Swipe-to-Delete with **Undo** in Cart.

### Full E-Commerce Flows
- **Complete Authentication & Recovery:** Sign In, Sign Up, Guest Mode, full **Forgot Password → 6-Digit OTP Verification → Reset Password**, and **Change Password**.
- **Catalog, Discovery & Pagination:** Infinite-scroll server pagination (`page` & `limit`), debounced keyword search + local Search History, Filter & Sort bottom sheet (price range, sort by popularity/price/rating), real Subcategory filtering (`subcategory[in]`), Recently Viewed products, Similar Products rail, and deep-link product sharing.
- **Cart, Wishlist & Saved Addresses:** Optimistic Wishlist with automatic rollback on failure, Saved Addresses CRUD (`/api/v1/addresses`), and Dual Checkout supporting **Stripe Checkout Session (WebView)** + **Cash on Delivery**.
- **Orders History & Delivery Stepper:** Fetches past orders (`/api/v1/orders/user/:userId`) with Paid/COD and Delivered/In-Transit badges plus a visual progress bar.
- **Standout Portfolio Features:**
  - **Compare Products:** Select up to 3 items side-by-side with automatic **Best Price** and **Top Rated** highlights.
  - **Velora AI Concierge:** Natural-language shopping assistant parsing budgets & keywords against live catalog data and returning clickable product cards directly in chat.

---

## Security & Engineering Practices

| Area | Implementation |
|------|----------------|
| **Secure Token Storage** | JWT stored via `flutter_secure_storage` (`SecureSessionManager`), never in plaintext `SharedPreferences`. |
| **Safe Network Logging** | `ApiLogsInterceptor` is guarded by `kDebugMode` and automatically redacts `token`, `authorization`, and password fields (`***REDACTED***`). |
| **Session Expiry (`401`)** | `DioApiClient` intercepts `401 Unauthorized`, clears secure credentials, resets state cubits, and redirects cleanly without retry loops. |
| **Offline Resilience** | TTL-based JSON read-through caching (`CacheManager`) for Categories, Brands, and Catalog + live `ConnectivityCubit` offline banner. |
| **Clean Separation** | Zero UI calls (`SnackBar`/`Navigator`) inside Cubits/BLoCs; one-shot feedback emitted via `Equatable` states and handled in `BlocListener`. |
| **Server-First Profile Sync** | Profile edits persist locally only after server confirmation. |

---

## Architecture

```mermaid
flowchart LR
  UI[Presentation: Screens & Widgets] --> BLoC[BLoC / Cubit + Equatable States]
  BLoC --> Repo[Domain: Abstract Repositories]
  Repo --> Impl[Data: Repository Implementations]
  Impl --> API[Core: DioApiClient + Redacted Logger + 401 Handler]
  Impl --> Cache[Core: CacheManager TTL JSON]
  Impl --> Secure[Core: SecureSessionManager + JWT Decoder]
```

### Project Structure

```text
lib/
├── core/
│   ├── app_di/          # GetIt abstraction-bound Dependency Injection
│   ├── cache/           # TTL JSON CacheManager, Search History, Recently Viewed
│   ├── connectivity/    # Live offline/online monitor (ConnectivityCubit)
│   ├── network/         # DioApiClient, ApiResult<T> sealed class, Redacted Logger
│   ├── routes_manager/  # go_router with Guest Mode & /product/:id deep links
│   ├── service/         # SecureSessionManager (flutter_secure_storage + JWT)
│   ├── settings/        # Persisted ThemeMode & Locale (EN/AR) cubit
│   ├── theme/           # Velora Material 3 Light & Dark themes + ThemeExtension
│   └── widget/          # VeloraLogo, VeloraProductCard, Shimmer, OfflineBanner
├── l10n/                # app_en.arb, app_ar.arb + generated AppLocalizations
└── features/
    ├── auth/            # SignIn, SignUp, ForgotPassword, VerifyOTP, Reset, ChangePassword
    ├── home/            # Curated Home, Hero Banner, Recently Viewed, Brands
    ├── catalog/         # Categories, Subcategories, Paginated Catalog, Filters, Details
    ├── cart/            # Smart Cart + Free Shipping Bar + Undoable Delete
    ├── wishlist/        # Optimistic Wishlist with error rollback
    ├── addresses/       # Saved Addresses Book (CRUD)
    ├── checkout/        # Dual Checkout (Stripe WebView + Cash on Delivery)
    ├── orders/          # Orders History & Visual Delivery Stepper
    ├── compare/         # Side-by-Side Product Comparison (up to 3 items)
    ├── concierge/       # Velora AI Shopping Concierge
    └── profile/         # Account, Server-First Update, Theme & Language Switches
```

---

## Testing & CI

Automated tests cover core security/caching, state management, and localized widget rendering:

- **Core Tests:** `CacheManager` (TTL expiry, corrupted JSON fallback, history caps), `SecureSessionManager` (secure storage isolation, JWT `userId` parsing, `401` logout stream), `SettingsCubit` (theme/locale persistence).
- **Feature BLoC/Cubit Tests:** `AuthBloc` (SignIn, ForgotPassword → OTP → ResetPassword, ChangePassword), `CatalogCubit` (pagination append, filter reset), `CartCubit` (free shipping math, undoable delete, error feedback), `WishlistCubit` (optimistic rollback), `CompareCubit` (max 3 cap, winner badges), `ConciergeCubit` (budget parsing).
- **Widget Tests:** Velora wordmark & Arabic localization rendering.
- **GitHub Actions CI (`.github/workflows/ci.yml`):** Automatically runs `flutter pub get`, `flutter gen-l10n`, `flutter analyze`, and `flutter test --coverage` on every push and pull request.

---

## Getting Started

```bash
# 1. Install dependencies
flutter pub get

# 2. Generate English & Arabic localizations
flutter gen-l10n

# 3. Verify static analysis & tests
flutter analyze
flutter test

# 4. Run the app
flutter run
```
