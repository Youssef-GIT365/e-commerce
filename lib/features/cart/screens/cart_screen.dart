import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/cubits/cart_cubit.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/core/service/session_manager.dart';
import 'package:ecommerce_app/core/widget/validators.dart';
import 'package:ecommerce_app/features/cart/widgets/cart_item_widget.dart';
import 'package:ecommerce_app/features/cart/widgets/total_price_and_checkout_botton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CartCubit>().loadCart();
  }

  void _showCheckoutSheet(BuildContext screenContext) {
    final session = getIt<SessionManager>();
    final detailsController =
        TextEditingController(text: session.userAddress);
    final phoneController = TextEditingController(
      text: session.userPhone.isNotEmpty ? session.userPhone : '01010700999',
    );
    final cityController = TextEditingController(text: 'Cairo');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: screenContext,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 20.h,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24.h,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Cash on Delivery Checkout',
                  style: getBoldStyle(
                    color: ColorManager.primary,
                    fontSize: 18.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                TextFormField(
                  controller: detailsController,
                  validator: AppValidators.validateFullName,
                  decoration: const InputDecoration(
                    labelText: 'Shipping Address Details',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  validator: AppValidators.validatePhoneNumber,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: cityController,
                  validator: AppValidators.validateFullName,
                  decoration: const InputDecoration(
                    labelText: 'City',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20.h),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final details = detailsController.text.trim();
                    final phone = phoneController.text.trim();
                    final city = cityController.text.trim();
                    Navigator.pop(sheetContext);
                    final success = await screenContext
                        .read<CartCubit>()
                        .checkoutCashOrder(
                          details: details,
                          phone: phone,
                          city: city,
                        );
                    if (success && screenContext.mounted) {
                      Navigator.pop(screenContext);
                    }
                  },
                  child: const Text('Confirm Order'),
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(() {
      detailsController.dispose();
      phoneController.dispose();
      cityController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: Text(
          'Cart',
          style: getMediumStyle(fontSize: 20, color: ColorManager.textColor),
        ),
        centerTitle: true,
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.cart.products.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'Clear Cart',
                onPressed: () => context.read<CartCubit>().clearCart(),
                icon: Icon(
                  Icons.delete_sweep_outlined,
                  color: ColorManager.primary,
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.isLoading && state.cart.products.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: ColorManager.primary),
            );
          }

          if (state.cart.products.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 72,
                    color: ColorManager.primary.withValues(alpha: 0.4),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Your cart is empty',
                    style: getSemiBoldStyle(
                      color: ColorManager.textColor,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Add products to start shopping',
                    style: getRegularStyle(
                      color: ColorManager.textColor.withValues(alpha: 0.6),
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            );
          }

          return Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppPadding.p14),
                child: Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        color: ColorManager.primary,
                        onRefresh: () => context.read<CartCubit>().loadCart(),
                        child: ListView.separated(
                          itemBuilder: (context, index) {
                            final item = state.cart.products[index];
                            return CartItemWidget(
                              item: item,
                              onDeleteTap: () => context
                                  .read<CartCubit>()
                                  .removeItem(item.product.id),
                              onDecrementTap: (value) => context
                                  .read<CartCubit>()
                                  .updateQuantity(item.product.id, value - 1),
                              onIncrementTap: (value) => context
                                  .read<CartCubit>()
                                  .updateQuantity(item.product.id, value + 1),
                            );
                          },
                          separatorBuilder: (context, index) =>
                              SizedBox(height: AppSize.s12.h),
                          itemCount: state.cart.products.length,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    TotalPriceAndCheckoutBotton(
                      totalPrice: state.cart.totalCartPrice.round(),
                      checkoutButtonOnTap: () => _showCheckoutSheet(context),
                    ),
                    SizedBox(height: 10.h),
                  ],
                ),
              ),
              if (state.isUpdating)
                Container(
                  color: Colors.black.withValues(alpha: 0.15),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: ColorManager.primary,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
