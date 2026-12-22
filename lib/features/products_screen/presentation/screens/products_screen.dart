import 'package:ecommerce_app/core/cubits/products_cubit.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/core/widget/home_screen_app_bar.dart';
import 'package:ecommerce_app/features/products_screen/presentation/widgets/custom_product_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductsScreen extends StatelessWidget {
  final ProductsScreenArgs args;

  const ProductsScreen({super.key, this.args = const ProductsScreenArgs()});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: HomeScreenAppBar(
        automaticallyImplyLeading: true,
        initialQuery: args.searchQuery,
        onSearchSubmitted: (query) {
          context.read<ProductsCubit>().loadProducts(
                categoryId: args.categoryId,
                brandId: args.brandId,
                searchQuery: query,
              );
        },
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppPadding.p16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (args.title != null && args.title!.isNotEmpty) ...[
              Text(
                args.title!,
                style: getSemiBoldStyle(
                  color: ColorManager.textColor,
                  fontSize: 18.sp,
                ),
              ),
              SizedBox(height: 12.h),
            ],
            Expanded(
              child: BlocBuilder<ProductsCubit, ProductsState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: ColorManager.primary,
                      ),
                    );
                  }

                  if (state.errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                            style: getMediumStyle(
                              color: ColorManager.textColor,
                              fontSize: 15.sp,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorManager.primary,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () =>
                                context.read<ProductsCubit>().loadProducts(
                                      categoryId: args.categoryId,
                                      brandId: args.brandId,
                                      searchQuery: args.searchQuery,
                                    ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state.products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 64,
                            color: ColorManager.primary.withValues(alpha: 0.5),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'No products found',
                            style: getMediumStyle(
                              color: ColorManager.textColor,
                              fontSize: 16.sp,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    color: ColorManager.primary,
                    onRefresh: () =>
                        context.read<ProductsCubit>().loadProducts(
                              categoryId: args.categoryId,
                              brandId: args.brandId,
                              searchQuery: args.searchQuery,
                            ),
                    child: GridView.builder(
                      itemCount: state.products.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, index) {
                        return CustomProductWidget(
                          product: state.products[index],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
