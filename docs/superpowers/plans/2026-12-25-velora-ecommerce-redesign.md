# Velora E-Commerce Redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild and elevate the Flutter e-commerce app into **Velora**, a CV-ready, Clean Architecture, bilingual (EN/AR), Light/Dark-themed shopping app with full API coverage, offline caching, tests, and CI.

**Architecture:** Feature-first Clean Architecture (`core/` + `features/{auth,home,catalog,cart,wishlist,addresses,checkout,orders,compare,concierge,profile}`), BLoC/Cubit with `Equatable` states, `get_it` DI bound to abstractions, `go_router` navigation with Guest Mode & deep linking, and `flutter_secure_storage` + JSON cache persistence.

**Tech Stack:** Flutter, `flutter_bloc`, `equatable`, `dio`, `get_it`, `go_router`, `flutter_secure_storage`, `shared_preferences`, `connectivity_plus`, `shimmer`, `google_fonts`, `webview_flutter`, `share_plus`, `flutter_localizations`, `bloc_test`, `mocktail`.

**Spec:** `docs/superpowers/specs/2026-12-25-velora-ecommerce-redesign.md` & `design-system/velora/MASTER.md`

## Global Constraints
- Follow exact color tokens and typography from `design-system/velora/MASTER.md` (`#1C1917`, `#FAFAF9`, `#A16207`, `#0C0A09`, `#171412`, `#D4A017`).
- Never hardcode credentials, tokens, or personal phone numbers in source files.
- Never call `SnackBarService`, `BotToast`, or `Navigator` directly inside Cubits/BLoCs; emit state and react in `BlocListener`.
- Every `State` class must extend `Equatable`.
- All API logging must be guarded by `kDebugMode` and redact `token` and `password`.
- All user-visible strings must support English (LTR) and Arabic (RTL) via `AppLocalizations`.

## Review Focus
1. **Expired/Invalid JWT (`401 Unauthorized`):** `DioApiClient` must clear secure session and trigger auth reset cleanly without infinite retry loops.
2. **Guest Mode protected actions:** Tapping Add to Cart, Wishlist, Checkout, or Orders while signed out must prompt Sign In cleanly without crashing or firing unauthenticated API calls.
3. **Offline launch & empty cache:** Opening Home/Catalog offline must serve cached data if available, or show a clean retry state with the Offline Banner if cache is empty.
4. **Profile update server failure:** Updating profile must wait for server confirmation before overwriting local cached user details.
5. **Pagination & filter reset:** Changing sort, price range, category, or search query must reset `page = 1`, clear stale list items, and prevent duplicate in-flight pagination requests.

---

### Task 1: Dependencies, Security Hardening, Cache & Connectivity Core
**Files:**
- Modify: `pubspec.yaml`, `lib/core/network/dio_api_client.dart`, `lib/core/network/api_logs_interceptors.dart`, `lib/core/network/end_points.dart`
- Create: `lib/core/service/secure_session_manager.dart`, `lib/core/cache/cache_manager.dart`, `lib/core/connectivity/connectivity_cubit.dart`
- Test: `test/core/cache_manager_test.dart`, `test/core/secure_session_manager_test.dart`

**Interfaces:**
- Produces: `SessionStorage` interface + `SecureSessionManager` (`token`, `userId` decoded from JWT, `isLoggedIn`, `saveSession`, `clearSession`, `onUnauthorized`), `CacheManager` (`writeJson`, `readJson`, `remove`), `ConnectivityCubit` (`isOffline`).

- [ ] **Step 1:** Update `pubspec.yaml` with pinned dependencies (`go_router`, `flutter_secure_storage`, `shimmer`, `connectivity_plus`, `google_fonts`, `webview_flutter`, `share_plus`, `flutter_localizations`, `intl`, dev: `mocktail`, `bloc_test`) and remove unused packages (`flutter_slidable`, `colornames`, `auto_size_text`, `flutter_easyloading`). Run `flutter pub get`.
- [ ] **Step 2:** Write unit tests in `test/core/cache_manager_test.dart` and `test/core/secure_session_manager_test.dart` covering TTL expiration, corrupted JSON fallback, JWT userId extraction, and `clearSession`.
- [ ] **Step 3:** Implement `SecureSessionManager`, `CacheManager`, `ConnectivityCubit`, `kDebugMode`-guarded redacted `ApiLogsInterceptor`, and `401` interceptor in `DioApiClient`. Update `EndPoints` with `addresses`, `userOrders(userId)`, `checkoutSession(cartId)`, `changePassword`.
- [ ] **Step 4:** Run `flutter test test/core/` and verify PASS. Commit.

---

### Task 2: Velora Design System, Theme, Real Localization (EN/AR) & Shared UI Kit
**Files:**
- Create: `l10n.yaml`, `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb`, `lib/core/theme/app_theme.dart`, `lib/core/settings/settings_cubit.dart`
- Create: `lib/core/widget/velora_logo.dart`, `lib/core/widget/velora_product_card.dart`, `lib/core/widget/product_shimmer_grid.dart`, `lib/core/widget/offline_banner.dart`, `lib/core/widget/guest_prompt_sheet.dart`
- Delete duplicate/typo files: `lib/core/widget/product_card.dart`, `lib/core/widget/main_botton.dart`
- Test: `test/core/settings_cubit_test.dart`

**Interfaces:**
- Produces: `AppTheme.light`, `AppTheme.dark`, `SettingsCubit` (`toggleTheme`, `setLocale`), `AppLocalizations.of(context)!`, `VeloraProductCard`.

- [ ] **Step 1:** Create `l10n.yaml`, `lib/l10n/app_en.arb`, and `lib/l10n/app_ar.arb` covering all app screens; run `flutter gen-l10n`.
- [ ] **Step 2:** Write BLoC test `test/core/settings_cubit_test.dart` verifying theme & locale persistence.
- [ ] **Step 3:** Implement `AppTheme` (Light & Dark Material 3 themes with `Cormorant`, `Montserrat`, `Cairo`), `SettingsCubit`, and shared UI widgets (`VeloraLogo`, `VeloraProductCard`, `ProductShimmerGrid`, `OfflineBanner`, `GuestPromptSheet`).
- [ ] **Step 4:** Run `flutter test test/core/settings_cubit_test.dart` and verify PASS. Commit.

---

### Task 3: Complete Auth Feature (Clean Architecture + OTP Recovery + Change Password)
**Files:**
- Rename/Refactor: `lib/features/auth/data/repositories_impl/auth_repository_impl.dart`, `lib/features/auth/domain/use_cases/{sign_in,sign_up,forgot_password,verify_reset_code,reset_password,change_password}_use_case.dart`
- Modify: `lib/features/auth/di/auth_di.dart`, `lib/features/auth/presentation/manager/{auth_bloc,auth_event,auth_state}.dart`
- Create/Update: `lib/features/auth/presentation/screens/{sign_in,sign_up,forgot_password,verify_otp,reset_password,change_password}_screen.dart`
- Test: `test/features/auth/auth_bloc_test.dart`

**Interfaces:**
- Produces: `AuthRepository` (abstract), `AuthBloc` supporting `SignInEvent`, `SignUpEvent`, `ForgotPasswordEvent`, `VerifyOtpEvent`, `ResetPasswordEvent`, `ChangePasswordEvent`.

- [ ] **Step 1:** Write `test/features/auth/auth_bloc_test.dart` testing SignIn success/failure, SignUp, ForgotPassword, VerifyOtp, ResetPassword, and ChangePassword state sequences.
- [ ] **Step 2:** Implement refactored `AuthRepository`, `RemoteAuthDataSource`, `AuthRepositoryImpl`, use cases, `AuthBloc`, and interface-bound `AuthDi`.
- [ ] **Step 3:** Build Velora-styled Auth screens with zero hardcoded credentials, Guest Mode continue button, 6-digit OTP input, and localized validation messages.
- [ ] **Step 4:** Run `flutter test test/features/auth/` and verify PASS. Commit.

---

### Task 4: Home, Categories, Paginated Catalog & Product Details (Feature-First + Offline Cache)
**Files:**
- Create: `lib/features/catalog/data/models/catalog_models.dart`, `lib/features/catalog/domain/repositories/catalog_repository.dart`, `lib/features/catalog/data/repositories_impl/catalog_repository_impl.dart`
- Create: `lib/features/home/presentation/cubit/home_cubit.dart`, `lib/features/catalog/presentation/cubit/{categories_cubit,catalog_cubit,product_details_cubit}.dart`
- Create/Update: `lib/features/main_layout/main_layout.dart`, `lib/features/home/presentation/screens/home_tab.dart`, `lib/features/catalog/presentation/screens/{categories_tab,catalog_screen,product_details_screen}.dart`, `lib/features/catalog/presentation/widgets/filter_sort_sheet.dart`
- Test: `test/features/catalog/catalog_cubit_test.dart`

**Interfaces:**
- Produces: `CatalogRepository` (`getCategories`, `getSubCategories`, `getBrands`, `getProducts(page, limit, categoryId, subCategoryId, brandId, keyword, sort, minPrice, maxPrice)`, `getProductById`), `CatalogCubit` (infinite scroll + filter + debounced search), `ProductDetailsScreen` (deep-linkable by `productId`).

- [ ] **Step 1:** Write `test/features/catalog/catalog_cubit_test.dart` covering pagination append, filter reset to page 1, no duplicate in-flight loads, and offline cache fallback.
- [ ] **Step 2:** Implement `CatalogRepositoryImpl` with `CacheManager` read-through caching, `HomeCubit`, `CategoriesCubit`, `CatalogCubit`, and `ProductDetailsCubit` (Equatable states).
- [ ] **Step 3:** Build Velora `MainLayout` (Liquid Glass floating bottom bar + `OfflineBanner`), `HomeTab` (Hero, Categories, Curated, Recently Viewed, AI Concierge shortcut), `CategoriesTab` (real `subCategoryId` filtering), `CatalogScreen` (Shimmer + Filter/Sort Bottom Sheet + Compare toggle), and `ProductDetailsScreen` (Hero gallery, conditional sizes only for fashion, Similar Products rail, Share deep-link).
- [ ] **Step 4:** Run `flutter test test/features/catalog/` and verify PASS. Commit.

---

### Task 5: Smart Cart, Wishlist, Saved Addresses & Dual Checkout (COD + Stripe WebView)
**Files:**
- Create: `lib/features/cart/{domain,data,presentation}/...` (`CartRepository`, `CartCubit`, `CartScreen`)
- Create: `lib/features/wishlist/{domain,data,presentation}/...` (`WishlistRepository`, `WishlistCubit`, `WishlistScreen`)
- Create: `lib/features/addresses/{domain,data,presentation}/...` (`AddressesRepository`, `AddressesCubit`, `AddressesScreen`)
- Create: `lib/features/checkout/presentation/screens/{checkout_screen,stripe_webview_screen}.dart`
- Test: `test/features/cart/cart_cubit_test.dart`, `test/features/wishlist/wishlist_cubit_test.dart`

**Interfaces:**
- Produces: `CartCubit` (emits `CartFeedback` via state, Free Shipping threshold calculation, undoable remove), `WishlistCubit` (optimistic toggle with rollback), `AddressesCubit` (list/add/delete addresses), `StripeWebViewScreen`.

- [ ] **Step 1:** Write `test/features/cart/cart_cubit_test.dart` and `test/features/wishlist/wishlist_cubit_test.dart` covering add/update/remove, optimistic wishlist rollback on error, and zero UI coupling.
- [ ] **Step 2:** Implement `CartRepositoryImpl`, `WishlistRepositoryImpl`, `AddressesRepositoryImpl`, and their Cubits with `Equatable` states.
- [ ] **Step 3:** Build `CartScreen` (Free Shipping progress bar + Undo delete snackbar), `WishlistScreen`, `AddressesScreen`, `CheckoutScreen` (Saved Address picker + COD vs Stripe radio cards), and `StripeWebViewScreen`.
- [ ] **Step 4:** Run `flutter test test/features/cart/ test/features/wishlist/` and verify PASS. Commit.

---

### Task 6: Orders History & Tracking, Compare Products & Velora AI Concierge
**Files:**
- Create: `lib/features/orders/{domain,data,presentation}/...` (`OrdersRepository`, `OrdersCubit`, `OrdersScreen`)
- Create: `lib/features/compare/presentation/{cubit/compare_cubit.dart,screens/compare_screen.dart}`
- Create: `lib/features/concierge/presentation/{cubit/concierge_cubit.dart,screens/concierge_screen.dart}`
- Test: `test/features/compare/compare_cubit_test.dart`, `test/features/concierge/concierge_cubit_test.dart`

**Interfaces:**
- Produces: `OrdersCubit` (fetches `/api/v1/orders/user/:userId`), `CompareCubit` (max 3 products, `bestPriceId`, `topRatedId`), `ConciergeCubit` (catalog-aware query parsing for budget, category, rating, and comparisons).

- [ ] **Step 1:** Write `test/features/compare/compare_cubit_test.dart` (max 3 cap, best price & top rating detection) and `test/features/concierge/concierge_cubit_test.dart` (budget parsing & product recommendations).
- [ ] **Step 2:** Implement `OrdersRepositoryImpl` + `OrdersCubit` + `OrdersScreen` (status pills + delivery timeline stepper), `CompareCubit` + `CompareScreen`, and `ConciergeCubit` + `ConciergeScreen`.
- [ ] **Step 3:** Run `flutter test test/features/compare/ test/features/concierge/` and verify PASS. Commit.

---

### Task 7: Profile Screen, `go_router` Wiring, Cleanup of Legacy `core/` Files & `main.dart`
**Files:**
- Create: `lib/core/routes_manager/app_router.dart`
- Modify: `lib/features/main_layout/profile_tab/presentation/profile_tab.dart`, `lib/core/app_di/di_setup.dart`, `lib/main.dart`
- Delete obsolete files: `lib/core/repository/store_repository.dart`, `lib/core/models/store_models.dart`, `lib/core/cubits/*.dart`, `lib/core/routes_manager/route_generator.dart`, `lib/features/products_screen/presentation/widgets/custom_product_widget.dart`
- Test: `test/widget_test.dart`

- [ ] **Step 1:** Implement `AppRouter` (`go_router`) with Guest-first initial route `/`, deep-link `/product/:id`, and all feature routes.
- [ ] **Step 2:** Update `ProfileTab` (server-first update before local sync, Theme & Language toggles, links to Orders, Saved Addresses, Change Password, Compare, and Guest Sign-In banner).
- [ ] **Step 3:** Wire `AppDi.setup()` and `main.dart` with `MaterialApp.router`, `AppTheme.light`/`dark`, `AppLocalizations`, and remove obsolete `StoreRepository` & `core/cubits/` files.
- [ ] **Step 4:** Write widget smoke test `test/widget_test.dart` verifying app boots in Guest Mode with Light/Dark & EN/AR support. Run `flutter test` and verify PASS. Commit.

---

### Task 8: GitHub Actions CI, Final Verification & Portfolio README
**Files:**
- Create: `.github/workflows/ci.yml`
- Modify: `README.md`

- [ ] **Step 1:** Create `.github/workflows/ci.yml` running `flutter pub get`, `flutter gen-l10n`, `flutter analyze`, and `flutter test` on push/PR.
- [ ] **Step 2:** Update `README.md` with accurate Velora documentation, Mermaid architecture diagram, feature matrix (100% matching actual code), security highlights, and setup instructions.
- [ ] **Step 3:** Run `flutter analyze` (expect 0 errors) and `flutter test` (expect all tests PASS). Commit.
