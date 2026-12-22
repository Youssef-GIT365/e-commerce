# Route E-Commerce App

A full-featured Flutter e-commerce mobile application built with **Clean Architecture**, **BLoC / Cubit**, **GetIt** dependency injection, and full RESTful API integration with the Route E-Commerce API (`https://ecommerce.routemisr.com`).

## Features

- **Authentication & Session Persistence**
  - Sign In, Sign Up, and Forgot Password flows with form validation.
  - Persistent JWT token storage with `SharedPreferences` and automatic token injection via Dio interceptors.
  - Auto-login on app launch and secure sign-out flow.
- **Home Screen**
  - Auto-playing promotional ads slider.
  - Dynamic **Categories**, **Brands**, and **Most Selling Products** sections with pull-to-refresh.
- **Categories & Subcategories**
  - Split-view category browser that dynamically loads subcategories and products per category.
- **Products & Search**
  - Product grid with filtering by Category, Brand, or real-time keyword search.
  - Discount pricing, ratings, quick wishlist toggle, and one-tap add to cart.
- **Product Details**
  - Image gallery carousel slider, expandable description, size & color selectors, interactive quantity counter with live total price calculation, wishlist toggle, and add-to-cart action.
- **Wishlist (Favourites)**
  - App-wide synchronized wishlist with optimistic UI updates, removal, and direct add-to-cart.
- **Shopping Cart & Checkout**
  - Live cart badge in the AppBar, quantity updates, item removal, clear cart, real-time total price, and **Cash on Delivery** checkout.
- **User Profile**
  - View and update user details (name, email, phone, address) and sign out cleanly.
- **Localization (i18n & RTL)**
  - Bilingual **Arabic & English** support with RTL/LTR layout adaptation.

## Tech Stack

- **Framework:** Flutter & Dart
- **Architecture:** Clean Architecture (Data, Domain, Presentation)
- **State Management:** `flutter_bloc` (BLoC & Cubit)
- **Dependency Injection:** `get_it`
- **Networking:** `dio` + custom logging & auth interceptors
- **Local Storage:** `shared_preferences`
- **UI & Utilities:** `flutter_screenutil`, `cached_network_image`, `carousel_slider_plus`, `smooth_page_indicator`, `flutter_svg`, `bot_toast`, `flutter_easyloading`, `readmore`

## Getting Started

```bash
flutter pub get
flutter run
```
