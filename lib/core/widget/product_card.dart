import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/cubits/cart_cubit.dart';
import 'package:ecommerce_app/core/cubits/wishlist_cubit.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/core/widget/heart_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        Routes.productDetails,
        arguments: product,
      ),
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: 195.w,
        margin: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          color: Colors.white,
          border: Border.all(
            width: 1.5,
            color: ColorManager.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(14.r)),
                    child: CachedNetworkImage(
                      imageUrl: product.imageCover,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: ColorManager.primary,
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: ColorManager.containerGray,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: ColorManager.primary,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: BlocBuilder<WishlistCubit, WishlistState>(
                      builder: (context, state) {
                        return HeartButton(
                          isFavourite: state.isFavourite(product.id),
                          onTap: () => context
                              .read<WishlistCubit>()
                              .toggleWishlist(product),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: EdgeInsets.all(8.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: getMediumStyle(
                        color: ColorManager.textColor,
                        fontSize: 14.sp,
                      ),
                    ),
                    Text(
                      product.description.replaceAll('\n', ' '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: getRegularStyle(
                        color: ColorManager.textColor.withValues(alpha: 0.7),
                        fontSize: 12.sp,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          "EGP ${product.effectivePrice.toStringAsFixed(0)}",
                          style: getSemiBoldStyle(
                            color: ColorManager.textColor,
                            fontSize: 14.sp,
                          ),
                        ),
                        if (product.hasDiscount) ...[
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              "${product.price.toStringAsFixed(0)} EGP",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: getTextWithLine(),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              "Review (${product.ratingsAverage})",
                              style: getRegularStyle(
                                color: ColorManager.textColor,
                                fontSize: 12.sp,
                              ),
                            ),
                            const Icon(
                              Icons.star_rate_rounded,
                              color: ColorManager.starRateColor,
                              size: 18,
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () =>
                              context.read<CartCubit>().addToCart(product.id),
                          child: Icon(
                            Icons.add_circle_rounded,
                            color: ColorManager.primary,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
