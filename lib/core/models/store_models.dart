class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String image;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.image,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
    );
  }
}

class SubCategoryModel {
  final String id;
  final String name;
  final String slug;
  final String categoryId;

  const SubCategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.categoryId,
  });

  factory SubCategoryModel.fromJson(Map<String, dynamic> json) {
    return SubCategoryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      categoryId: (json['category'] ?? '').toString(),
    );
  }
}

class BrandModel {
  final String id;
  final String name;
  final String slug;
  final String image;

  const BrandModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.image,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
    );
  }
}

class ProductModel {
  final String id;
  final String title;
  final String description;
  final double price;
  final double? priceAfterDiscount;
  final String imageCover;
  final List<String> images;
  final double ratingsAverage;
  final int ratingsQuantity;
  final int sold;
  final int quantity;
  final CategoryModel? category;
  final BrandModel? brand;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.priceAfterDiscount,
    required this.imageCover,
    required this.images,
    required this.ratingsAverage,
    required this.ratingsQuantity,
    required this.sold,
    required this.quantity,
    this.category,
    this.brand,
  });

  double get effectivePrice => priceAfterDiscount ?? price;

  bool get hasDiscount =>
      priceAfterDiscount != null && priceAfterDiscount! < price;

  double get discountPercentage {
    if (!hasDiscount || price <= 0) return 0;
    return (((price - priceAfterDiscount!) / price) * 100).roundToDouble();
  }

  List<String> get galleryImages {
    final list = <String>[];
    if (imageCover.isNotEmpty) list.add(imageCover);
    for (final img in images) {
      if (img.isNotEmpty && !list.contains(img)) {
        list.add(img);
      }
    }
    return list;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    final parsedImages = rawImages is List
        ? rawImages.map((e) => _normalizeImageUrl(e.toString())).toList()
        : <String>[];

    final rawCover = (json['imageCover'] ?? '').toString();

    return ProductModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      priceAfterDiscount: (json['priceAfterDiscount'] as num?)?.toDouble(),
      imageCover: _normalizeImageUrl(rawCover),
      images: parsedImages,
      ratingsAverage: (json['ratingsAverage'] as num?)?.toDouble() ?? 0.0,
      ratingsQuantity: (json['ratingsQuantity'] as num?)?.toInt() ?? 0,
      sold: (json['sold'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      brand: json['brand'] is Map<String, dynamic>
          ? BrandModel.fromJson(json['brand'] as Map<String, dynamic>)
          : null,
    );
  }

  static String _normalizeImageUrl(String url) {
    if (url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    return 'https://ecommerce.routemisr.com/Route-Academy-products/$url';
  }
}

class CartItemModel {
  final String id;
  final int count;
  final double price;
  final ProductModel product;

  const CartItemModel({
    required this.id,
    required this.count,
    required this.price,
    required this.product,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'];
    final product = rawProduct is Map<String, dynamic>
        ? ProductModel.fromJson(rawProduct)
        : ProductModel(
            id: rawProduct?.toString() ?? '',
            title: 'Product',
            description: '',
            price: (json['price'] as num?)?.toDouble() ?? 0.0,
            imageCover: '',
            images: const [],
            ratingsAverage: 0,
            ratingsQuantity: 0,
            sold: 0,
            quantity: 1,
          );

    return CartItemModel(
      id: (json['_id'] ?? product.id).toString(),
      count: (json['count'] as num?)?.toInt() ?? 1,
      price: (json['price'] as num?)?.toDouble() ?? product.effectivePrice,
      product: product,
    );
  }
}

class CartModel {
  final String cartId;
  final int numOfCartItems;
  final double totalCartPrice;
  final List<CartItemModel> products;

  const CartModel({
    required this.cartId,
    required this.numOfCartItems,
    required this.totalCartPrice,
    required this.products,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    final rawProducts = data['products'];
    final items = rawProducts is List
        ? rawProducts
            .whereType<Map<String, dynamic>>()
            .map(CartItemModel.fromJson)
            .toList()
        : <CartItemModel>[];

    return CartModel(
      cartId: (json['cartId'] ?? data['_id'] ?? '').toString(),
      numOfCartItems: (json['numOfCartItems'] as num?)?.toInt() ?? items.length,
      totalCartPrice: (data['totalCartPrice'] as num?)?.toDouble() ?? 0.0,
      products: items,
    );
  }
}

class ProductsScreenArgs {
  final String? title;
  final String? categoryId;
  final String? brandId;
  final String? searchQuery;

  const ProductsScreenArgs({
    this.title,
    this.categoryId,
    this.brandId,
    this.searchQuery,
  });
}
