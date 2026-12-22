import 'package:ecommerce_app/core/cubits/categories_cubit.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/font_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/features/main_layout/categories/presentation/widgets/category_card_item.dart';
import 'package:ecommerce_app/features/main_layout/categories/presentation/widgets/sub_category_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SubCategoriesList extends StatelessWidget {
  const SubCategoriesList({super.key});

  void _openCategoryProducts(BuildContext context, CategoryModel category) {
    Navigator.pushNamed(
      context,
      Routes.productsScreenRoute,
      arguments: ProductsScreenArgs(
        title: category.name,
        categoryId: category.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 2,
      child: BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (context, state) {
          final selected = state.selectedCategory;
          if (selected == null) {
            return const SizedBox.shrink();
          }

          return CustomScrollView(
            slivers: <Widget>[
              SliverToBoxAdapter(
                child: Text(
                  selected.name,
                  style: getBoldStyle(
                    color: ColorManager.primary,
                    fontSize: FontSize.s16.sp,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: CategoryCardItem(
                  selected.name,
                  selected.image,
                  () => _openCategoryProducts(context, selected),
                ),
              ),
              if (state.isLoadingSubCategories)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 32.h),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: ColorManager.primary,
                      ),
                    ),
                  ),
                )
              else if (state.subCategories.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 24.h),
                    child: Center(
                      child: Text(
                        'Tap "Shop Now" to browse products in ${selected.name}',
                        textAlign: TextAlign.center,
                        style: getRegularStyle(
                          color: ColorManager.textColor.withValues(alpha: 0.7),
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    childCount: state.subCategories.length,
                    (context, index) {
                      final sub = state.subCategories[index];
                      return SubCategoryItem(
                        sub.name,
                        selected.image,
                        () => _openCategoryProducts(context, selected),
                      );
                    },
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.72,
                    mainAxisSpacing: AppSize.s8,
                    crossAxisSpacing: AppSize.s8,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
