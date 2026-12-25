import 'package:ecommerce_app/features/catalog/data/models/catalog_models.dart';
import 'package:equatable/equatable.dart';

class CartItemModel extends Equatable {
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

  @override
  List<Object?> get props => [id, count, price, product];
}

class CartModel extends Equatable {
  final String cartId;
  final int numOfCartItems;
  final double totalCartPrice;
  final List<CartItemModel> products;

  const CartModel({
    this.cartId = '',
    this.numOfCartItems = 0,
    this.totalCartPrice = 0,
    this.products = const [],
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

  @override
  List<Object?> get props => [cartId, numOfCartItems, totalCartPrice, products];
}
