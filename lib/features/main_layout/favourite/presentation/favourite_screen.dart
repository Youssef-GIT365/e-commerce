import 'package:ecommerce_app/core/cubits/wishlist_cubit.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/features/main_layout/favourite/presentation/widgets/favourite_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FavouriteScreen extends StatelessWidget {
  const FavouriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WishlistCubit, WishlistState>(
      builder: (context, state) {
        if (state.isLoading && state.items.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: ColorManager.primary),
          );
        }

        if (state.items.isEmpty) {
          return RefreshIndicator(
            color: ColorManager.primary,
            onRefresh: () => context.read<WishlistCubit>().loadWishlist(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: 160.h),
                Icon(
                  Icons.favorite_border_rounded,
                  size: 72,
                  color: ColorManager.primary.withValues(alpha: 0.4),
                ),
                SizedBox(height: 16.h),
                Center(
                  child: Text(
                    'Your wishlist is empty',
                    style: getSemiBoldStyle(
                      color: ColorManager.textColor,
                      fontSize: 18.sp,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Center(
                  child: Text(
                    'Tap the heart icon on any product to save it here',
                    style: getRegularStyle(
                      color: ColorManager.textColor.withValues(alpha: 0.6),
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: ColorManager.primary,
          onRefresh: () => context.read<WishlistCubit>().loadWishlist(),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSize.s14.w,
              vertical: AppSize.s10.h,
            ),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: state.items.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSize.s8.h),
                  child: FavoriteItem(product: state.items[index]),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
