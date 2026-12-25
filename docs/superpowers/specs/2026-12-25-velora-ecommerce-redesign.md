# Velora E-Commerce Redesign — Design Spec

**Date:** 2026-12-25
**Design System Source:** `design-system/velora/MASTER.md`
**Interactive UI Preview:** `design-system/velora/ui-ux-preview.html`

## 1. Intent & Goal
Transform the existing Route Academy course Flutter app into **Velora (فيلورا)** — a portfolio-grade, production-styled E-Commerce application with a refined luxury visual identity, clean Feature-First architecture, real security practices, full Route E-Commerce API utilization, standout UX features, automated tests, and CI.

## 2. Visual & UX Direction
- **Brand:** Velora (فيلورا) — Obsidian (`#1C1917`), Warm Alabaster (`#FAFAF9`), Burnished Gold (`#A16207` / `#D4A017` dark), Liquid Glass floating bottom navigation.
- **Themes:** Full Material 3 Light & Dark themes using semantic tokens (`Theme.of(context)`), persisted via `SettingsCubit`.
- **Localization:** Real English (LTR) & Arabic (RTL) via `flutter_localizations` + `.arb` files (`Cormorant` + `Montserrat` for EN, `Cairo` for AR).
- **UX Polish:** Guest Mode on launch (no forced login wall), Shimmer loading skeletons, Offline caching + Connectivity banner, Hero transitions, Free Shipping progress bar, Undoable cart item deletion, Conditional product variants (sizes only for fashion).

## 3. Functional Scope
1. **Security & Code Hygiene:** `flutter_secure_storage` for JWT, `kDebugMode`-guarded redacted API logs, `401` auto-logout interceptor, zero hardcoded credentials/phones, fixed typos, deduplicated widgets, interface-based DI.
2. **Auth Flows:** Sign In, Sign Up, Guest Mode, Forgot Password → 6-digit OTP Verification → Reset Password, Change Password.
3. **Catalog & Discovery:** Home (Hero, Categories, Curated, Recently Viewed), Categories with real `subcategory[in]` filtering, Paginated Catalog with debounced search + Filter/Sort bottom sheet, Product Details with Similar Products + Share deep-link.
4. **Cart, Wishlist, Addresses & Checkout:** Optimistic Wishlist, Smart Cart (Free Shipping bar + Undo), Saved Addresses CRUD (`/api/v1/addresses`), Dual Checkout (Cash on Delivery + Stripe Checkout Session WebView).
5. **Orders & Standout Features:** Orders History & Delivery Stepper (`/api/v1/orders/user/:id`), Compare Products (up to 3 items with Best Price / Top Rated badges), Velora AI Shopping Concierge (smart catalog-backed chat assistant).
6. **Quality & Presentation:** Unit & BLoC tests (`bloc_test`, `mocktail`), GitHub Actions CI, truthful portfolio `README.md`.

## 4. Constraints
- Backend remains `https://ecommerce.routemisr.com` REST API (no custom backend server required).
- SDK constraint `^3.3.4` (Flutter 3.x compatible).
- No emojis used as structural UI icons; consistent Material/SVG vector icons.
- Zero UI side-effects (`SnackBarService`/`BotToast`) inside Cubits/BLoCs — emitted via state and handled in `BlocListener`.
