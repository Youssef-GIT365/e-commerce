import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomBrandWidget extends StatelessWidget {
  final BrandModel brand;

  const CustomBrandWidget({super.key, required this.brand});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        Routes.productsScreenRoute,
        arguments: ProductsScreenArgs(
          title: brand.name,
          brandId: brand.id,
        ),
      ),
      borderRadius: BorderRadius.circular(12.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 84.h,
            width: 84.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: ColorManager.primary.withValues(alpha: 0.2),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: CachedNetworkImage(
              fit: BoxFit.contain,
              imageUrl: brand.image,
              placeholder: (context, url) => Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ColorManager.primary,
                ),
              ),
              errorWidget: (context, url, error) => Icon(
                Icons.storefront_outlined,
                color: ColorManager.primary,
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            brand.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style:
                getRegularStyle(color: ColorManager.darkBlue, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }
}
