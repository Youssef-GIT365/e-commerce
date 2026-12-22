import 'package:ecommerce_app/core/cubits/cart_cubit.dart';
import 'package:ecommerce_app/core/models/store_models.dart';
import 'package:ecommerce_app/core/resources/assets_manager.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/font_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class HomeScreenAppBar extends StatefulWidget implements PreferredSizeWidget {
  final bool? automaticallyImplyLeading;
  final String? initialQuery;
  final ValueChanged<String>? onSearchSubmitted;

  const HomeScreenAppBar({
    super.key,
    this.automaticallyImplyLeading,
    this.initialQuery,
    this.onSearchSubmitted,
  });

  @override
  State<HomeScreenAppBar> createState() => _HomeScreenAppBarState();

  @override
  Size get preferredSize => Size(0, 130.h);
}

class _HomeScreenAppBarState extends State<HomeScreenAppBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch(String value) {
    final query = value.trim();
    if (widget.onSearchSubmitted != null) {
      widget.onSearchSubmitted!(query);
      return;
    }
    if (query.isEmpty) return;
    Navigator.pushNamed(
      context,
      Routes.productsScreenRoute,
      arguments: ProductsScreenArgs(
        title: 'Search: "$query"',
        searchQuery: query,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      surfaceTintColor: Colors.white,
      backgroundColor: Colors.white,
      automaticallyImplyLeading: widget.automaticallyImplyLeading ?? false,
      title: SvgPicture.asset(
        SvgAssets.routeLogo,
        height: 25.h,
        width: 25.w,
        colorFilter:
            const ColorFilter.mode(ColorManager.textColor, BlendMode.srcIn),
      ),
      bottom: PreferredSize(
        preferredSize: const Size(AppSize.s100, AppSize.s60),
        child: Padding(
          padding: const EdgeInsets.all(AppPadding.p8),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onFieldSubmitted: _handleSearch,
                  cursorColor: ColorManager.primary,
                  style: getRegularStyle(
                      color: ColorManager.primary, fontSize: FontSize.s16),
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: AppMargin.m12.w, vertical: AppMargin.m8.h),
                    focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10000),
                        borderSide: BorderSide(
                            width: AppSize.s1, color: ColorManager.primary)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10000),
                        borderSide: BorderSide(
                            width: AppSize.s1, color: ColorManager.primary)),
                    disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10000),
                        borderSide: BorderSide(
                            width: AppSize.s1, color: ColorManager.primary)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10000),
                        borderSide: BorderSide(
                            width: AppSize.s1, color: ColorManager.primary)),
                    errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10000),
                        borderSide: BorderSide(
                            width: AppSize.s1, color: ColorManager.error)),
                    prefixIcon: IconButton(
                      onPressed: () => _handleSearch(_searchController.text),
                      icon: ImageIcon(
                        AssetImage(IconsAssets.icSearch),
                        color: ColorManager.primary,
                      ),
                    ),
                    hintText: "what do you search for?",
                    hintStyle: getRegularStyle(
                        color: ColorManager.primary, fontSize: FontSize.s16),
                  ),
                ),
              ),
              BlocBuilder<CartCubit, CartState>(
                builder: (context, state) {
                  final count = state.cart.numOfCartItems;
                  return IconButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, Routes.cartRoute),
                    icon: Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      backgroundColor: ColorManager.primary,
                      child: ImageIcon(
                        AssetImage(IconsAssets.icCart),
                        color: ColorManager.primary,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
