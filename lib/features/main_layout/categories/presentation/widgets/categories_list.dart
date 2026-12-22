import 'package:ecommerce_app/core/cubits/categories_cubit.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/features/main_layout/categories/presentation/widgets/category_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoriesList extends StatelessWidget {
  const CategoriesList({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (context, state) {
          return Container(
            decoration: BoxDecoration(
              color: ColorManager.containerGray,
              border: Border(
                top: BorderSide(
                  width: AppSize.s2,
                  color: ColorManager.primary.withValues(alpha: 0.3),
                ),
                left: BorderSide(
                  width: AppSize.s2,
                  color: ColorManager.primary.withValues(alpha: 0.3),
                ),
                bottom: BorderSide(
                  width: AppSize.s2,
                  color: ColorManager.primary.withValues(alpha: 0.3),
                ),
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSize.s12),
                bottomLeft: Radius.circular(AppSize.s12),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSize.s12),
                bottomLeft: Radius.circular(AppSize.s12),
              ),
              child: ListView.builder(
                itemCount: state.categories.length,
                itemBuilder: (context, index) => CategoryItem(
                  index,
                  state.categories[index].name,
                  state.selectedIndex == index,
                  (i) => context.read<CategoriesCubit>().selectCategory(i),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
