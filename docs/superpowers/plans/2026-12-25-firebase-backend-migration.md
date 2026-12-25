# Velora Firebase Backend Migration Plan

> **Goal:** Replace the shared Route REST API (`ecommerce.routemisr.com`) with a dedicated **Firebase** backend (**Firebase Auth** + **Cloud Firestore** + **Firestore Security Rules**), taking advantage of Velora's Clean Architecture so **zero BLoCs, Cubits, or UI screens need to be rewritten**.

**Architecture:** Swap the `*_repository_impl.dart` implementations behind the existing abstract repository interfaces (`AuthRepository`, `CatalogRepository`, `CartRepository`, `WishlistRepository`, `AddressesRepository`, `OrdersRepository`, `ProfileRepository`) and bind them in `AppDi`.

---

## Firestore Schema

```text
categories/{categoryId}            -> { name, slug, image }
subcategories/{subCategoryId}      -> { name, slug, categoryId }
brands/{brandId}                   -> { name, slug, image }
products/{productId}               -> { title, description, price, priceAfterDiscount,
                                        imageCover, images[], categoryId, category,
                                        subCategoryId, brandId, brand, ratingsAverage,
                                        ratingsQuantity, sold, quantity, createdAt }

users/{uid}                        -> { name, email, phone, address, createdAt }
users/{uid}/cart/{productId}       -> { count, price, product, updatedAt }
users/{uid}/wishlist/{productId}   -> { product, addedAt }
users/{uid}/addresses/{addressId}  -> { name, details, phone, city }

orders/{orderId}                   -> { userId, cartItems[], shippingAddress,
                                        totalOrderPrice, paymentMethodType,
                                        isPaid, isDelivered, status, createdAt }
```

---

## Migration Tasks (6 Phases)

### Task 1: Firebase Project Setup & Dependencies
- Add `firebase_core`, `firebase_auth`, `cloud_firestore` (and optional `google_sign_in`) to `pubspec.yaml`.
- Run `flutterfire configure` (generates `lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`).
- Initialize `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` in `lib/main.dart`.
- Add `firestore.rules` to repo root enforcing public catalog reads (Guest Mode) and strict `request.auth.uid == uid` isolation for `users/` and `orders/`.

### Task 2: Firebase Auth Repository (`FirebaseAuthRepositoryImpl`)
- Implement `AuthRepository` using `FirebaseAuth` + `FirebaseFirestore` (`users/{uid}`):
  - `signIn` → `signInWithEmailAndPassword` + sync profile to `SecureSessionManager`.
  - `signUp` → `createUserWithEmailAndPassword` + create `users/{uid}` document.
  - `forgotPassword` → `sendPasswordResetEmail` (real Firebase reset email link).
  - `changePassword` → `reauthenticateWithCredential` + `updatePassword`.
  - Optional: add `signInWithGoogle()` button on `SignInScreen`.
- Wire `FirebaseAuth.instance.authStateChanges()` to keep session state in sync.
- Unit tests using `mocktail` / `firebase_auth_mocks`.

### Task 3: Firestore Catalog & Auto-Seeder (`FirebaseCatalogRepositoryImpl`)
- Create `lib/core/firebase/firestore_seeder.dart` to seed Categories, Subcategories, Brands, and 20+ curated Products into Firestore if `products` is empty.
- Implement `CatalogRepository` over `FirebaseFirestore` with:
  - Cursor/limit pagination (`limit` + `startAfterDocument`).
  - Category, Subcategory, Brand, Price range (`isLessThanOrEqualTo`), and Sort (`orderBy`) queries.
  - Existing `CacheManager` read-through caching preserved for Offline Mode.
- Unit tests with `fake_cloud_firestore`.

### Task 4: Firestore Cart, Wishlist, Addresses & Profile Repositories
- Implement `FirebaseCartRepositoryImpl` on `users/{uid}/cart` (add, increment/decrement, remove, clear, `createCashOrder` writing to `orders/` and clearing cart in a `WriteBatch`).
- Implement `FirebaseWishlistRepositoryImpl` on `users/{uid}/wishlist`.
- Implement `FirebaseAddressesRepositoryImpl` on `users/{uid}/addresses`.
- Implement `FirebaseProfileRepositoryImpl` updating `users/{uid}` + `FirebaseAuth.currentUser?.updateDisplayName`.
- Unit tests with `fake_cloud_firestore`.

### Task 5: Firestore Orders & Real-Time Tracking (`FirebaseOrdersRepositoryImpl`)
- Implement `OrdersRepository` querying `orders` where `userId == uid`, ordered by `createdAt` descending.
- Optional upgrade: expose a real-time `Stream<List<OrderModel>>` so order status (`confirmed` → `packed` → `in_transit` → `delivered`) updates live in the UI when changed in Firebase Console!

### Task 6: Swap DI Bindings, Cleanup & Verification
- Update `lib/core/app_di/di_setup.dart` and `AuthDi` to register Firebase repository implementations behind the existing interfaces.
- Remove unused Route API constants/endpoints if fully migrated (or keep behind a feature flag `USE_FIREBASE=true` for comparison).
- Run `flutter analyze`, `flutter test`, and update `README.md` with Firebase architecture + Firestore Security Rules highlights.
