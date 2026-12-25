// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'VELORA';

  @override
  String get navHome => 'Home';

  @override
  String get navCategories => 'Explore';

  @override
  String get navOrders => 'Orders';

  @override
  String get navProfile => 'Profile';

  @override
  String get navWishlist => 'Saved';

  @override
  String get searchHint => 'Search products, brands...';

  @override
  String get offlineBanner => 'Offline mode — showing cached catalog';

  @override
  String get guestBannerTitle => 'Browsing as Guest';

  @override
  String get guestBannerSubtitle =>
      'Sign in to sync your cart, wishlist, and order tracking.';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUp => 'Create Account';

  @override
  String get signOut => 'Sign Out';

  @override
  String get continueAsGuest => 'Continue as Guest';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInSubtitle => 'Sign in to access your Velora account';

  @override
  String get createAccountSubtitle =>
      'Join Velora for curated tech & lifestyle essentials';

  @override
  String get emailLabel => 'Email Address';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get phoneLabel => 'Mobile Number';

  @override
  String get phoneHint => '01XXXXXXXXX';

  @override
  String get addressLabel => 'Address';

  @override
  String get cityLabel => 'City';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Reset Password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and we will send a 6-digit verification code.';

  @override
  String get sendResetCode => 'Send Reset Code';

  @override
  String get verifyOtpTitle => 'Verify Code';

  @override
  String get verifyOtpSubtitle => 'Enter the 6-digit code sent to your email';

  @override
  String get verifyCode => 'Verify Code';

  @override
  String get newPasswordTitle => 'Set New Password';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get currentPasswordLabel => 'Current Password';

  @override
  String get resetPasswordBtn => 'Update Password';

  @override
  String get changePassword => 'Change Password';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get heroBadge => 'NEW SEASON 2026';

  @override
  String get heroTitle => 'Quiet Luxury, Delivered Today.';

  @override
  String get heroSubtitle =>
      'Curated tech & lifestyle essentials with express delivery.';

  @override
  String get exploreCollection => 'Explore Collection';

  @override
  String get categories => 'Categories';

  @override
  String get brands => 'Brands';

  @override
  String get curatedForYou => 'Curated For You';

  @override
  String get recentlyViewed => 'Recently Viewed';

  @override
  String get seeAll => 'See all';

  @override
  String get catalog => 'Catalog';

  @override
  String get filterAndSort => 'Filter & Sort';

  @override
  String get sortBy => 'Sort By';

  @override
  String get sortPopular => 'Most Popular';

  @override
  String get sortPriceLow => 'Price: Low to High';

  @override
  String get sortPriceHigh => 'Price: High to Low';

  @override
  String get sortTopRated => 'Top Rated';

  @override
  String get maxPrice => 'Max Price';

  @override
  String get reset => 'Reset';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get noProductsFound => 'No products found';

  @override
  String get retry => 'Retry';

  @override
  String get inStock => 'In Stock';

  @override
  String get outOfStock => 'Out of Stock';

  @override
  String get selectSize => 'Select Size';

  @override
  String get finishColor => 'Finish / Color';

  @override
  String get productDetails => 'Product Details';

  @override
  String get similarProducts => 'Similar Products';

  @override
  String get totalPrice => 'Total Price';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String get addedToCart => 'Added to cart';

  @override
  String get shoppingCart => 'Shopping Cart';

  @override
  String get emptyCartTitle => 'Your cart is empty';

  @override
  String get emptyCartSubtitle => 'Explore our curated catalog to add items';

  @override
  String get freeShippingUnlocked => 'Unlocked Free Express Shipping!';

  @override
  String freeShippingRemaining(String amount) {
    return 'Add EGP $amount more for Free Shipping';
  }

  @override
  String get subtotal => 'Subtotal';

  @override
  String get shipping => 'Shipping';

  @override
  String get free => 'FREE';

  @override
  String get total => 'Total';

  @override
  String get proceedToCheckout => 'Proceed to Checkout';

  @override
  String get itemRemoved => 'Item removed from cart';

  @override
  String get undo => 'UNDO';

  @override
  String get clearCart => 'Clear Cart';

  @override
  String get checkout => 'Checkout';

  @override
  String get savedAddresses => 'Saved Addresses';

  @override
  String get addNewAddress => 'Add New Address';

  @override
  String get addressAlias => 'Label (Home, Office)';

  @override
  String get addressDetails => 'Street & Building Details';

  @override
  String get noAddressesYet => 'No saved addresses yet';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get cashOnDelivery => 'Cash on Delivery';

  @override
  String get cashOnDeliveryDesc => 'Pay cash when your order arrives';

  @override
  String get onlineCardStripe => 'Online Card (Stripe)';

  @override
  String get onlineCardStripeDesc =>
      'Visa / Mastercard • Encrypted Stripe Checkout';

  @override
  String get confirmOrder => 'Confirm & Pay';

  @override
  String get orderPlacedSuccess => 'Order placed successfully!';

  @override
  String get myOrders => 'My Orders';

  @override
  String get noOrdersYet => 'You haven\'t placed any orders yet';

  @override
  String get orderPaid => 'Paid';

  @override
  String get orderUnpaid => 'Cash on Delivery';

  @override
  String get orderDelivered => 'Delivered';

  @override
  String get orderInTransit => 'In Transit';

  @override
  String get wishlist => 'Saved Items';

  @override
  String get emptyWishlistTitle => 'Your wishlist is empty';

  @override
  String get emptyWishlistSubtitle =>
      'Tap the heart icon on any product to save it here';

  @override
  String get compareProducts => 'Compare Products';

  @override
  String get compare => 'Compare';

  @override
  String get bestPrice => 'Best Price';

  @override
  String get topRated => 'Top Rated';

  @override
  String get compareEmpty =>
      'Select at least 2 products from the catalog to compare side-by-side.';

  @override
  String get aiConcierge => 'Velora AI Concierge';

  @override
  String get aiGreeting =>
      'Welcome to Velora AI Concierge! Ask for gifts, budget picks, or product recommendations.';

  @override
  String get aiInputHint => 'Ask for gifts, deals, budget picks...';

  @override
  String get aiPromptGift => 'Gift under 5000 EGP';

  @override
  String get aiPromptTopRated => 'Top rated products';

  @override
  String get aiPromptElectronics => 'Best electronics deals';

  @override
  String get account => 'Account';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark';

  @override
  String get lightMode => 'Light';

  @override
  String get language => 'Language';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get signInRequiredTitle => 'Sign In Required';

  @override
  String get signInRequiredMessage =>
      'Please sign in to your Velora account to continue.';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get delete => 'Delete';

  @override
  String shareProduct(String title) {
    return 'Check out $title on Velora!';
  }
}
