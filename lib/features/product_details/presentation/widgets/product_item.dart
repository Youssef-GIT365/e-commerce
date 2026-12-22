import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/widget/heart_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductItem extends StatelessWidget {
  const ProductItem({
    super.key,
    required this.imageUrl,
    this.onTap,
    this.isFavourite = false,
  });

  final String imageUrl;
  final void Function()? onTap;
  final bool isFavourite;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      placeholder: (context, url) => Container(
        height: 300.h,
        decoration: BoxDecoration(
          color: ColorManager.containerGray,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Center(
          child: CircularProgressIndicator(color: ColorManager.primary),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        height: 300.h,
        decoration: BoxDecoration(
          color: ColorManager.containerGray,
          borderRadius: BorderRadius.circular(15.r),
        ),
        child: Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            size: 48,
            color: ColorManager.primary,
          ),
        ),
      ),
      imageBuilder: (context, image) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        height: 300.h,
        decoration: BoxDecoration(
          image: DecorationImage(image: image, fit: BoxFit.cover),
          borderRadius: BorderRadius.circular(15.r),
        ),
        alignment: Alignment.topRight,
        child: HeartButton(
          isFavourite: isFavourite,
          onTap: onTap,
        ),
      ),
    );
  }
}
