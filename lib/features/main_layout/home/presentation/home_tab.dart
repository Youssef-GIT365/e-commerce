import 'dart:async';

import 'package:ecommerce_app/core/cubits/home_cubit.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/assets_manager.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/core/widget/product_card.dart';
import 'package:ecommerce_app/features/main_layout/home/presentation/widgets/custom_ads_widget.dart';
import 'package:ecommerce_app/features/main_layout/home/presentation/widgets/custom_brand_widget.dart';
import 'package:ecommerce_app/features/main_layout/home/presentation/widgets/custom_category_widget.dart';
import 'package:ecommerce_app/features/main_layout/home/presentation/widgets/custom_section_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  int _currentIndex = 0;
  late Timer _timer;

  final List<String> adsImages = [
    ImageAssets.carouselSlider1,
    ImageAssets.carouselSlider2,
    ImageAssets.carouselSlider3,
  ];

  @override
  void initState() {
    super.initState();
    _startImageSwitching();
  }

  void _startImageSwitching() {
    _timer = Timer.periodic(const Duration(milliseconds: 3000), (Timer timer) {
      if (!mounted) return;
      setState(() {
        _currentIndex = (_currentIndex + 1) % adsImages.length;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        if (state.isLoading && state.categories.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: ColorManager.primary),
          );
        }

        if (state.errorMessage != null && state.categories.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off_rounded,
                      size: 56, color: ColorManager.primary),
                  SizedBox(height: 12.h),
                  Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                    style: getMediumStyle(
                        color: ColorManager.textColor, fontSize: 16.sp),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => context.read<HomeCubit>().loadHomeData(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          color: ColorManager.primary,
          onRefresh: () => context.read<HomeCubit>().loadHomeData(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                CustomAdsWidget(
                  adsImages: adsImages,
                  currentIndex: _currentIndex,
                  timer: _timer,
                ),
                if (state.categories.isNotEmpty) ...[
                  CustomSectionBar(
                    sectionNname: 'Categories',
                    function: () => Navigator.pushNamed(
                      context,
                      Routes.productsScreenRoute,
                      arguments: const ProductsScreenArgs(title: 'All Products'),
                    ),
                  ),
                  SizedBox(
                    height: 260.h,
                    child: GridView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      scrollDirection: Axis.horizontal,
                      itemCount: state.categories.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.15,
                      ),
                      itemBuilder: (context, index) {
                        return CustomCategoryWidget(
                          category: state.categories[index],
                        );
                      },
                    ),
                  ),
                ],
                if (state.brands.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  CustomSectionBar(
                    sectionNname: 'Brands',
                    function: () => Navigator.pushNamed(
                      context,
                      Routes.productsScreenRoute,
                      arguments: const ProductsScreenArgs(title: 'All Brands'),
                    ),
                  ),
                  SizedBox(
                    height: 240.h,
                    child: GridView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      scrollDirection: Axis.horizontal,
                      itemCount: state.brands.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.15,
                      ),
                      itemBuilder: (context, index) {
                        return CustomBrandWidget(brand: state.brands[index]);
                      },
                    ),
                  ),
                ],
                if (state.products.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  CustomSectionBar(
                    sectionNname: 'Most Selling Products',
                    function: () => Navigator.pushNamed(
                      context,
                      Routes.productsScreenRoute,
                      arguments:
                          const ProductsScreenArgs(title: 'Most Selling'),
                    ),
                  ),
                  SizedBox(
                    height: 295.h,
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      scrollDirection: Axis.horizontal,
                      itemCount: state.products.length,
                      itemBuilder: (context, index) {
                        return ProductCard(product: state.products[index]);
                      },
                    ),
                  ),
                ],
                SizedBox(height: 20.h),
              ],
            ),
          ),
        );
      },
    );
  }
}
