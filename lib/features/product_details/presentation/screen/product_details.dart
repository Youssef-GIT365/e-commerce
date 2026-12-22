import 'package:ecommerce_app/core/cubits/cart_cubit.dart';
import 'package:ecommerce_app/core/cubits/wishlist_cubit.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/core/widget/custom_elevated_button.dart';
import 'package:ecommerce_app/features/product_details/presentation/widgets/product_color.dart';
import 'package:ecommerce_app/features/product_details/presentation/widgets/product_description.dart';
import 'package:ecommerce_app/features/product_details/presentation/widgets/product_item.dart';
import 'package:ecommerce_app/features/product_details/presentation/widgets/product_label.dart';
import 'package:ecommerce_app/features/product_details/presentation/widgets/product_rating.dart';
import 'package:ecommerce_app/features/product_details/presentation/widgets/product_size.dart';
import 'package:ecommerce_app/features/product_details/presentation/widgets/product_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductDetails extends StatefulWidget {
  final ProductModel? product;

  const ProductDetails({super.key, this.product});

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product Details')),
        body: const Center(child: Text('Product not found')),
      );
    }

    final gallery = product.galleryImages;
    final totalPrice = product.effectivePrice * _quantity;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        centerTitle: true,
        title: Text(
          'Product Details',
          style: getMediumStyle(color: ColorManager.appBarTitleColor)
              .copyWith(fontSize: 20.sp),
        ),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              final count = state.cart.numOfCartItems;
              return IconButton(
                onPressed: () => Navigator.pushNamed(context, Routes.cartRoute),
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  backgroundColor: ColorManager.primary,
                  child: Icon(
                    Icons.shopping_cart_outlined,
                    color: ColorManager.primary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 50.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<WishlistCubit, WishlistState>(
                builder: (context, wishlistState) {
                  final isFav = wishlistState.isFavourite(product.id);
                  return ProductSlider(
                    items: gallery.isNotEmpty
                        ? gallery
                            .map(
                              (url) => ProductItem(
                                imageUrl: url,
                                isFavourite: isFav,
                                onTap: () => context
                                    .read<WishlistCubit>()
                                    .toggleWishlist(product),
                              ),
                            )
                            .toList()
                        : [
                            ProductItem(
                              imageUrl: product.imageCover,
                              isFavourite: isFav,
                              onTap: () => context
                                  .read<WishlistCubit>()
                                  .toggleWishlist(product),
                            ),
                          ],
                    initialIndex: 0,
                  );
                },
              ),
              SizedBox(height: 24.h),
              ProductLabel(
                productName: product.title,
                productPrice: 'EGP ${product.effectivePrice.toStringAsFixed(0)}',
              ),
              SizedBox(height: 16.h),
              ProductRating(
                productBuyers: '${product.sold}',
                productRating:
                    '${product.ratingsAverage} (${product.ratingsQuantity})',
                quantity: _quantity,
                onIncrement: (_) => setState(() => _quantity++),
                onDecrement: (_) {
                  if (_quantity > 1) {
                    setState(() => _quantity--);
                  }
                },
              ),
              SizedBox(height: 16.h),
              ProductDescription(
                productDescription: product.description,
              ),
              SizedBox(height: 12.h),
              ProductSize(
                size: const [38, 39, 40, 41, 42],
                onSelected: () {},
              ),
              SizedBox(height: 20.h),
              Text(
                'Color',
                style: getMediumStyle(color: ColorManager.appBarTitleColor)
                    .copyWith(fontSize: 18.sp),
              ),
              ProductColor(
                color: const [
                  Colors.black,
                  Colors.red,
                  Colors.blueAccent,
                  Colors.green,
                ],
                onSelected: () {},
              ),
              SizedBox(height: 36.h),
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total price',
                        style: getMediumStyle(
                          color: ColorManager.primary.withValues(alpha: .6),
                        ).copyWith(fontSize: 16.sp),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'EGP ${totalPrice.toStringAsFixed(0)}',
                        style:
                            getBoldStyle(color: ColorManager.appBarTitleColor)
                                .copyWith(fontSize: 18.sp),
                      ),
                    ],
                  ),
                  SizedBox(width: 24.w),
                  Expanded(
                    child: CustomElevatedButton(
                      label: 'Add to cart',
                      onTap: () => context
                          .read<CartCubit>()
                          .addToCart(product.id, quantity: _quantity),
                      prefixIcon: Icon(
                        Icons.add_shopping_cart_outlined,
                        color: ColorManager.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
