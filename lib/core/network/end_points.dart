class EndPoints {
  EndPoints._();

  // Auth
  static const String signIn = "/api/v1/auth/signin";
  static const String signUp = "/api/v1/auth/signup";
  static const String forgotPasswords = "/api/v1/auth/forgotPasswords";
  static const String verifyResetCode = "/api/v1/auth/verifyResetCode";
  static const String resetPassword = "/api/v1/auth/resetPassword";

  // Catalog
  static const String categories = "/api/v1/categories";
  static String subCategoriesForCategory(String categoryId) =>
      "/api/v1/categories/$categoryId/subcategories";
  static const String brands = "/api/v1/brands";
  static const String products = "/api/v1/products";
  static String productById(String id) => "/api/v1/products/$id";

  // Cart
  static const String cart = "/api/v1/cart";
  static String cartItem(String productId) => "/api/v1/cart/$productId";

  // Wishlist
  static const String wishlist = "/api/v1/wishlist";
  static String wishlistItem(String productId) => "/api/v1/wishlist/$productId";

  // Orders
  static String cashOrder(String cartId) => "/api/v1/orders/$cartId";

  // User
  static const String updateMe = "/api/v1/users/updateMe/";
}
