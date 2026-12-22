import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomCategoryWidget extends StatelessWidget {
  final CategoryModel category;

  const CustomCategoryWidget({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        Routes.productsScreenRoute,
        arguments: ProductsScreenArgs(
          title: category.name,
          categoryId: category.id,
        ),
      ),
      borderRadius: BorderRadius.circular(12.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipOval(
            child: CachedNetworkImage(
              height: 90.h,
              width: 90.h,
              fit: BoxFit.cover,
              imageUrl: category.image,
              placeholder: (context, url) => Container(
                color: ColorManager.containerGray,
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: ColorManager.primary,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: ColorManager.containerGray,
                child: Icon(
                  Icons.category_outlined,
                  color: ColorManager.primary,
                ),
              ),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style:
                getRegularStyle(color: ColorManager.darkBlue, fontSize: 13.sp),
          ),
        ],
      ),
    );
  }
}
