import 'package:equatable/equatable.dart';

class CategoryModel extends Equatable {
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

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'slug': slug,
        'image': image,
      };

  @override
  List<Object?> get props => [id, name, slug, image];
}

class SubCategoryModel extends Equatable {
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

  @override
  List<Object?> get props => [id, name, slug, categoryId];
}

class BrandModel extends Equatable {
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

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'slug': slug,
        'image': image,
      };

  @override
  List<Object?> get props => [id, name, slug, image];
}

class ProductModel extends Equatable {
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

  int get discountPercentage {
    if (!hasDiscount || price <= 0) return 0;
    return (((price - priceAfterDiscount!) / price) * 100).round();
  }

  bool get isFashionItem {
    final cat = (category?.name ?? '').toLowerCase();
    final t = title.toLowerCase();
    return cat.contains('fashion') ||
        cat.contains('men') ||
        cat.contains('women') ||
        t.contains('shirt') ||
        t.contains('shoe') ||
        t.contains('sneaker') ||
        t.contains('jacket') ||
        t.contains('dress') ||
        t.contains('pants');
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

  Map<String, dynamic> toJson() => {
        '_id': id,
        'title': title,
        'description': description,
        'price': price,
        if (priceAfterDiscount != null)
          'priceAfterDiscount': priceAfterDiscount,
        'imageCover': imageCover,
        'images': images,
        'ratingsAverage': ratingsAverage,
        'ratingsQuantity': ratingsQuantity,
        'sold': sold,
        'quantity': quantity,
        if (category != null) 'category': category!.toJson(),
        if (brand != null) 'brand': brand!.toJson(),
      };

  static String _normalizeImageUrl(String url) {
    if (url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    return 'https://ecommerce.routemisr.com/Route-Academy-products/$url';
  }

  @override
  List<Object?> get props => [
        id,
        title,
        price,
        priceAfterDiscount,
        imageCover,
        ratingsAverage,
        quantity,
      ];
}

class PaginatedProducts extends Equatable {
  final List<ProductModel> items;
  final int currentPage;
  final int totalPages;
  final bool fromCache;

  const PaginatedProducts({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    this.fromCache = false,
  });

  bool get hasMore => currentPage < totalPages;

  @override
  List<Object?> get props => [items, currentPage, totalPages, fromCache];
}

class CatalogFilter extends Equatable {
  final String? title;
  final String? categoryId;
  final String? subCategoryId;
  final String? brandId;
  final String? searchQuery;
  final String? sort;
  final double? minPrice;
  final double? maxPrice;

  const CatalogFilter({
    this.title,
    this.categoryId,
    this.subCategoryId,
    this.brandId,
    this.searchQuery,
    this.sort,
    this.minPrice,
    this.maxPrice,
  });

  CatalogFilter copyWith({
    String? title,
    String? categoryId,
    String? subCategoryId,
    String? brandId,
    String? searchQuery,
    String? sort,
    double? minPrice,
    double? maxPrice,
    bool clearSort = false,
    bool clearPrice = false,
  }) {
    return CatalogFilter(
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      subCategoryId: subCategoryId ?? this.subCategoryId,
      brandId: brandId ?? this.brandId,
      searchQuery: searchQuery ?? this.searchQuery,
      sort: clearSort ? null : (sort ?? this.sort),
      minPrice: clearPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearPrice ? null : (maxPrice ?? this.maxPrice),
    );
  }

  @override
  List<Object?> get props => [
        title,
        categoryId,
        subCategoryId,
        brandId,
        searchQuery,
        sort,
        minPrice,
        maxPrice,
      ];
}
