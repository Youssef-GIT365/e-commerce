import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/cubits/cart_cubit.dart';
import 'package:ecommerce_app/core/cubits/wishlist_cubit.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/constants_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/core/widget/heart_button.dart';
import 'package:ecommerce_app/features/main_layout/favourite/presentation/widgets/add_to_cart_button.dart';
import 'package:ecommerce_app/features/main_layout/favourite/presentation/widgets/favourite_item_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FavoriteItem extends StatelessWidget {
  const FavoriteItem({super.key, required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, Routes.productDetails, arguments: product);
      },
      borderRadius: BorderRadius.circular(AppSize.s16.r),
      child: Container(
        height: AppSize.s135.h,
        padding: EdgeInsets.only(right: AppSize.s8.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSize.s16.r),
          border: Border.all(color: ColorManager.primary.withValues(alpha: .3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSize.s16.r),
                border: Border.all(
                  color: ColorManager.primary.withValues(alpha: .4),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSize.s16.r),
                child: CachedNetworkImage(
                  width: AppSize.s120.w,
                  height: AppSize.s135.h,
                  fit: BoxFit.cover,
                  imageUrl: product.imageCover,
                  placeholder: (context, url) => Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorManager.primary,
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: AppSize.s120.w,
                    color: ColorManager.containerGray,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: ColorManager.primary,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: AppSize.s8.w),
                child: FavouriteItemDetails(product: product),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                HeartButton(
                  isFavourite: true,
                  onTap: () =>
                      context.read<WishlistCubit>().toggleWishlist(product),
                ),
                SizedBox(height: AppSize.s10.h),
                AddToCartButton(
                  onPressed: () =>
                      context.read<CartCubit>().addToCart(product.id),
                  text: AppConstants.addToCart,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
