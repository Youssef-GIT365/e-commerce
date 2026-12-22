import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/assets_manager.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/core/widget/product_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartItemWidget extends StatelessWidget {
  const CartItemWidget({
    super.key,
    required this.item,
    required this.onDeleteTap,
    required this.onIncrementTap,
    required this.onDecrementTap,
  });

  final CartItemModel item;
  final VoidCallback onDeleteTap;
  final void Function(int value) onIncrementTap;
  final void Function(int value) onDecrementTap;

  @override
  Widget build(BuildContext context) {
    bool isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;

    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        Routes.productDetails,
        arguments: item.product,
      ),
      borderRadius: BorderRadius.circular(15.r),
      child: Container(
        height: isPortrait ? height * 0.145 : width * 0.23,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: ColorManager.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15.r),
                border: Border.all(
                  color: ColorManager.primary.withValues(alpha: 0.3),
                ),
              ),
              child: CachedNetworkImage(
                imageUrl: item.product.imageCover,
                fit: BoxFit.cover,
                height: isPortrait ? height * 0.145 : height * 0.23,
                width: isPortrait ? width * 0.29 : 165.w,
                placeholder: (context, url) => Container(
                  width: isPortrait ? width * 0.29 : 165.w,
                  color: ColorManager.containerGray,
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: ColorManager.primary,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  width: isPortrait ? width * 0.29 : 165.w,
                  color: ColorManager.containerGray,
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: ColorManager.primary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppPadding.p8.w,
                  vertical: AppPadding.p8.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.product.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: getBoldStyle(
                              color: ColorManager.textColor,
                              fontSize: AppSize.s16.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        InkWell(
                          onTap: onDeleteTap,
                          child: Image.asset(
                            IconsAssets.icDelete,
                            color: ColorManager.textColor,
                            height: 22.h,
                          ),
                        ),
                      ],
                    ),
                    if (item.product.brand != null ||
                        item.product.category != null)
                      Text(
                        item.product.brand?.name ??
                            item.product.category?.name ??
                            '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: getRegularStyle(
                          color: ColorManager.textColor.withValues(alpha: 0.6),
                          fontSize: AppSize.s14.sp,
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'EGP ${item.price.toStringAsFixed(0)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: getBoldStyle(
                              color: ColorManager.textColor,
                              fontSize: AppSize.s16.sp,
                            ),
                          ),
                        ),
                        ProductCounter(
                          add: onIncrementTap,
                          productCounter: item.count,
                          remove: onDecrementTap,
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
