import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/features/main_layout/favourite/presentation/widgets/custom_txt_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FavouriteItemDetails extends StatelessWidget {
  const FavouriteItemDetails({required this.product, super.key});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        CustomTextWgt(
          data: product.title,
          textStyle: getSemiBoldStyle(
            color: ColorManager.primaryDark,
            fontSize: AppSize.s16.sp,
          ),
        ),
        if (product.brand != null || product.category != null)
          CustomTextWgt(
            data: product.brand?.name ?? product.category?.name ?? '',
            textStyle: getRegularStyle(
              color: ColorManager.primaryDark.withValues(alpha: 0.7),
              fontSize: AppSize.s14.sp,
            ),
          ),
        Row(
          children: [
            CustomTextWgt(
              data: 'EGP ${product.effectivePrice.toStringAsFixed(0)}',
              textStyle: getSemiBoldStyle(
                color: ColorManager.primaryDark,
                fontSize: AppSize.s16.sp,
              ).copyWith(letterSpacing: 0.17),
            ),
            if (product.hasDiscount) ...[
              SizedBox(width: 6.w),
              Flexible(
                child: CustomTextWgt(
                  data: 'EGP ${product.price.toStringAsFixed(0)}',
                  textStyle: getMediumStyle(
                    color: ColorManager.appBarTitleColor.withValues(alpha: .6),
                  ).copyWith(
                    letterSpacing: 0.17,
                    decoration: TextDecoration.lineThrough,
                    fontSize: AppSize.s12.sp,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
