import 'package:ecommerce_app/core/cubits/categories_cubit.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/features/main_layout/categories/presentation/widgets/categories_list.dart';
import 'package:ecommerce_app/features/main_layout/categories/presentation/widgets/sub_categories_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CategoriesTab extends StatelessWidget {
  const CategoriesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        if (state.isLoadingCategories && state.categories.isEmpty) {
          return Center(
            child: CircularProgressIndicator(color: ColorManager.primary),
          );
        }

        if (state.errorMessage != null && state.categories.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.errorMessage!,
                  style: getMediumStyle(
                      color: ColorManager.textColor, fontSize: 16.sp),
                ),
                SizedBox(height: 12.h),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () =>
                      context.read<CategoriesCubit>().loadCategories(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        return const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppPadding.p12,
            vertical: AppPadding.p12,
          ),
          child: Row(
            children: [
              CategoriesList(),
              SizedBox(width: AppSize.s16),
              SubCategoriesList(),
            ],
          ),
        );
      },
    );
  }
}
