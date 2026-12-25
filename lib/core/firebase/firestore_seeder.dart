import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreSeeder {
  final FirebaseFirestore _firestore;

  FirestoreSeeder(this._firestore);

  Future<bool> seedIfEmpty() async {
    try {
      final existing = await _firestore.collection('products').limit(1).get();
      if (existing.docs.isNotEmpty) return true;

      final batch = _firestore.batch();

      for (final cat in _categories) {
        batch.set(
          _firestore.collection('categories').doc(cat['_id'] as String),
          cat,
        );
      }

      for (final sub in _subCategories) {
        batch.set(
          _firestore.collection('subcategories').doc(sub['_id'] as String),
          sub,
        );
      }

      for (final brand in _brands) {
        batch.set(
          _firestore.collection('brands').doc(brand['_id'] as String),
          brand,
        );
      }

      for (final product in _products) {
        batch.set(
          _firestore.collection('products').doc(product['_id'] as String),
          product,
        );
      }

      await batch.commit();
      return true;
    } catch (_) {
      // Seeding is best-effort (e.g. guest user before sign-in).
      return false;
    }
  }

  static const _categories = <Map<String, dynamic>>[
    {
      '_id': 'cat_electronics',
      'name': 'Electronics',
      'slug': 'electronics',
      'image':
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800',
    },
    {
      '_id': 'cat_fashion',
      'name': 'Fashion',
      'slug': 'fashion',
      'image':
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800',
    },
    {
      '_id': 'cat_accessories',
      'name': 'Accessories',
      'slug': 'accessories',
      'image':
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800',
    },
    {
      '_id': 'cat_home',
      'name': 'Home & Living',
      'slug': 'home-living',
      'image':
          'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800',
    },
  ];

  static const _subCategories = <Map<String, dynamic>>[
    {
      '_id': 'sub_headphones',
      'name': 'Headphones',
      'slug': 'headphones',
      'category': 'cat_electronics',
    },
    {
      '_id': 'sub_smartwatches',
      'name': 'Smartwatches',
      'slug': 'smartwatches',
      'category': 'cat_electronics',
    },
    {
      '_id': 'sub_laptops',
      'name': 'Laptops',
      'slug': 'laptops',
      'category': 'cat_electronics',
    },
    {
      '_id': 'sub_sneakers',
      'name': 'Sneakers',
      'slug': 'sneakers',
      'category': 'cat_fashion',
    },
    {
      '_id': 'sub_outerwear',
      'name': 'Outerwear',
      'slug': 'outerwear',
      'category': 'cat_fashion',
    },
    {
      '_id': 'sub_bags',
      'name': 'Leather Bags',
      'slug': 'leather-bags',
      'category': 'cat_accessories',
    },
    {
      '_id': 'sub_eyewear',
      'name': 'Eyewear',
      'slug': 'eyewear',
      'category': 'cat_accessories',
    },
    {
      '_id': 'sub_lighting',
      'name': 'Minimal Lighting',
      'slug': 'minimal-lighting',
      'category': 'cat_home',
    },
  ];

  static const _brands = <Map<String, dynamic>>[
    {
      '_id': 'brand_sony',
      'name': 'Sony',
      'slug': 'sony',
      'image':
          'https://images.unsplash.com/photo-1583394838336-acd977736f90?w=400',
    },
    {
      '_id': 'brand_apple',
      'name': 'Apple',
      'slug': 'apple',
      'image':
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400',
    },
    {
      '_id': 'brand_nike',
      'name': 'Nike',
      'slug': 'nike',
      'image':
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400',
    },
    {
      '_id': 'brand_velora',
      'name': 'Velora Atelier',
      'slug': 'velora-atelier',
      'image':
          'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=400',
    },
  ];

  static const _products = <Map<String, dynamic>>[
    {
      '_id': 'prod_sony_xm5',
      'title': 'Sony WH-1000XM5 Studio Wireless Headphones',
      'description':
          'Industry-leading dual-processor active noise cancellation, 30-hour battery life, multipoint Bluetooth, and ultra-light soft-fit leather.',
      'price': 14990,
      'priceAfterDiscount': 12490,
      'imageCover':
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800',
      'images': [
        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800',
        'https://images.unsplash.com/photo-1583394838336-acd977736f90?w=800',
      ],
      'ratingsAverage': 4.9,
      'ratingsQuantity': 312,
      'sold': 480,
      'quantity': 14,
      'categoryId': 'cat_electronics',
      'subCategoryId': 'sub_headphones',
      'brandId': 'brand_sony',
      'category': {
        '_id': 'cat_electronics',
        'name': 'Electronics',
        'slug': 'electronics',
        'image': '',
      },
      'brand': {
        '_id': 'brand_sony',
        'name': 'Sony',
        'slug': 'sony',
        'image': '',
      },
    },
    {
      '_id': 'prod_apple_watch',
      'title': 'Apple Watch Series 9 Titanium Edition',
      'description':
          'Always-On Retina LTPO OLED display, S9 SiP dual-core chip, double-tap gesture, precision health telemetry, and fast magnetic charging.',
      'price': 16500,
      'priceAfterDiscount': 14800,
      'imageCover':
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800',
      'images': [
        'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800',
      ],
      'ratingsAverage': 4.8,
      'ratingsQuantity': 184,
      'sold': 310,
      'quantity': 8,
      'categoryId': 'cat_electronics',
      'subCategoryId': 'sub_smartwatches',
      'brandId': 'brand_apple',
      'category': {
        '_id': 'cat_electronics',
        'name': 'Electronics',
        'slug': 'electronics',
        'image': '',
      },
      'brand': {
        '_id': 'brand_apple',
        'name': 'Apple',
        'slug': 'apple',
        'image': '',
      },
    },
    {
      '_id': 'prod_macbook_air',
      'title': 'MacBook Air M3 Midnight 13-inch',
      'description':
          'Blazing-fast Apple M3 silicon, Liquid Retina display, fanless silent design, MagSafe 3 charging, and up to 18 hours of battery life.',
      'price': 48500,
      'priceAfterDiscount': 44900,
      'imageCover':
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=800',
      'images': [
        'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=800',
      ],
      'ratingsAverage': 4.9,
      'ratingsQuantity': 225,
      'sold': 195,
      'quantity': 6,
      'categoryId': 'cat_electronics',
      'subCategoryId': 'sub_laptops',
      'brandId': 'brand_apple',
      'category': {
        '_id': 'cat_electronics',
        'name': 'Electronics',
        'slug': 'electronics',
        'image': '',
      },
      'brand': {
        '_id': 'brand_apple',
        'name': 'Apple',
        'slug': 'apple',
        'image': '',
      },
    },
    {
      '_id': 'prod_nike_pegasus',
      'title': 'Nike Air Pegasus Obsidian Runner Sneakers',
      'description':
          'Responsive Zoom Air cushioning paired with breathable engineered mesh built for all-day street comfort and performance.',
      'price': 5200,
      'priceAfterDiscount': 4290,
      'imageCover':
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800',
      'images': [
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800',
      ],
      'ratingsAverage': 4.7,
      'ratingsQuantity': 246,
      'sold': 620,
      'quantity': 22,
      'categoryId': 'cat_fashion',
      'subCategoryId': 'sub_sneakers',
      'brandId': 'brand_nike',
      'category': {
        '_id': 'cat_fashion',
        'name': 'Fashion',
        'slug': 'fashion',
        'image': '',
      },
      'brand': {
        '_id': 'brand_nike',
        'name': 'Nike',
        'slug': 'nike',
        'image': '',
      },
    },
    {
      '_id': 'prod_velora_jacket',
      'title': 'Velora Tailored Cashmere Blend Overcoat Jacket',
      'description':
          'Minimalist structured outerwear crafted from Italian wool-cashmere blend with satin lining and horn buttons.',
      'price': 6800,
      'priceAfterDiscount': 5490,
      'imageCover':
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=800',
      'images': [
        'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=800',
      ],
      'ratingsAverage': 4.8,
      'ratingsQuantity': 91,
      'sold': 140,
      'quantity': 11,
      'categoryId': 'cat_fashion',
      'subCategoryId': 'sub_outerwear',
      'brandId': 'brand_velora',
      'category': {
        '_id': 'cat_fashion',
        'name': 'Fashion',
        'slug': 'fashion',
        'image': '',
      },
      'brand': {
        '_id': 'brand_velora',
        'name': 'Velora Atelier',
        'slug': 'velora-atelier',
        'image': '',
      },
    },
    {
      '_id': 'prod_velora_bag',
      'title': 'Artisan Full-Grain Leather Weekender Bag',
      'description':
          'Hand-finished Italian full-grain leather with solid brushed brass hardware and padded 16-inch laptop compartment.',
      'price': 3650,
      'imageCover':
          'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=800',
      'images': [
        'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=800',
      ],
      'ratingsAverage': 4.9,
      'ratingsQuantity': 97,
      'sold': 215,
      'quantity': 9,
      'categoryId': 'cat_accessories',
      'subCategoryId': 'sub_bags',
      'brandId': 'brand_velora',
      'category': {
        '_id': 'cat_accessories',
        'name': 'Accessories',
        'slug': 'accessories',
        'image': '',
      },
      'brand': {
        '_id': 'brand_velora',
        'name': 'Velora Atelier',
        'slug': 'velora-atelier',
        'image': '',
      },
    },
    {
      '_id': 'prod_eyewear',
      'title': 'Velora Noir Polarized Acetate Sunglasses',
      'description':
          'Handcrafted Japanese acetate frames with UV400 polarized mineral glass lenses and titanium hinges.',
      'price': 2450,
      'priceAfterDiscount': 1990,
      'imageCover':
          'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=800',
      'images': [
        'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=800',
      ],
      'ratingsAverage': 4.6,
      'ratingsQuantity': 134,
      'sold': 390,
      'quantity': 19,
      'categoryId': 'cat_accessories',
      'subCategoryId': 'sub_eyewear',
      'brandId': 'brand_velora',
      'category': {
        '_id': 'cat_accessories',
        'name': 'Accessories',
        'slug': 'accessories',
        'image': '',
      },
      'brand': {
        '_id': 'brand_velora',
        'name': 'Velora Atelier',
        'slug': 'velora-atelier',
        'image': '',
      },
    },
    {
      '_id': 'prod_minimal_lamp',
      'title': 'Architectural Brass & Matte Obsidian Desk Lamp',
      'description':
          'Warm 2700K dimmable LED architectural lamp in anodized matte black aluminum with solid brushed brass accents.',
      'price': 2890,
      'priceAfterDiscount': 2390,
      'imageCover':
          'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800',
      'images': [
        'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=800',
      ],
      'ratingsAverage': 4.8,
      'ratingsQuantity': 68,
      'sold': 165,
      'quantity': 12,
      'categoryId': 'cat_home',
      'subCategoryId': 'sub_lighting',
      'brandId': 'brand_velora',
      'category': {
        '_id': 'cat_home',
        'name': 'Home & Living',
        'slug': 'home-living',
        'image': '',
      },
      'brand': {
        '_id': 'brand_velora',
        'name': 'Velora Atelier',
        'slug': 'velora-atelier',
        'image': '',
      },
    },
  ];
}
