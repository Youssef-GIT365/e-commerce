import 'package:ecommerce_app/core/app_di/di_setup.dart';
import 'package:ecommerce_app/core/cubits/cart_cubit.dart';
import 'package:ecommerce_app/core/cubits/wishlist_cubit.dart';
import 'package:ecommerce_app/core/network/api_result.dart';
import 'package:ecommerce_app/core/repository/store_repository.dart';
import 'package:ecommerce_app/core/resources/assets_manager.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/font_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/core/service/session_manager.dart';
import 'package:ecommerce_app/core/service/snackbar_service.dart';
import 'package:ecommerce_app/core/widget/custom_elevated_button.dart';
import 'package:ecommerce_app/core/widget/main_text_field.dart';
import 'package:ecommerce_app/core/widget/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  ProfileTabState createState() => ProfileTabState();
}

class ProfileTabState extends State<ProfileTab> {
  final _formKey = GlobalKey<FormState>();
  final _session = getIt<SessionManager>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  bool isFullNameReadOnly = true;
  bool isEmailReadOnly = true;
  bool isMobileNumberReadOnly = true;
  bool isAddressReadOnly = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _session.userName);
    _emailController = TextEditingController(text: _session.userEmail);
    _phoneController = TextEditingController(text: _session.userPhone);
    _addressController = TextEditingController(text: _session.userAddress);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    EasyLoading.show();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();

    await _session.updateUserInfo(
      name: name,
      email: email,
      phone: phone,
      address: address,
    );

    if (phone.isNotEmpty) {
      final result = await getIt<StoreRepository>().updateUserProfile(
        name: name,
        email: email,
        phone: phone,
      );
      EasyLoading.dismiss();
      switch (result) {
        case SuccessRequest():
          SnackBarService.showSuccessMessage('Profile updated successfully');
        case FailureRequest(exception: final ex):
          SnackBarService.showWarningMessage(
            ex.message ?? 'Saved locally; server update returned an error',
          );
      }
    } else {
      EasyLoading.dismiss();
      SnackBarService.showSuccessMessage('Profile saved');
    }

    if (mounted) {
      setState(() {
        isFullNameReadOnly = true;
        isEmailReadOnly = true;
        isMobileNumberReadOnly = true;
        isAddressReadOnly = true;
      });
    }
  }

  Future<void> _logout() async {
    await _session.clearSession();
    if (!mounted) return;
    context.read<CartCubit>().reset();
    context.read<WishlistCubit>().reset();
    SnackBarService.showSuccessMessage('Signed out successfully');
    Navigator.pushNamedAndRemoveUntil(
      context,
      Routes.signInRoute,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasEditableField = !isFullNameReadOnly ||
        !isEmailReadOnly ||
        !isMobileNumberReadOnly ||
        !isAddressReadOnly;

    return Padding(
      padding: const EdgeInsets.all(AppPadding.p20),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SvgPicture.asset(
                      SvgAssets.routeLogo,
                      height: AppSize.s40,
                      colorFilter: ColorFilter.mode(
                        ColorManager.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: _logout,
                      icon: Icon(
                        Icons.logout_rounded,
                        color: ColorManager.error,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSize.s20.h),
                Text(
                  'Welcome, ${_nameController.text}',
                  style: getSemiBoldStyle(
                    color: ColorManager.primary,
                    fontSize: FontSize.s18,
                  ),
                ),
                if (_emailController.text.isNotEmpty)
                  Text(
                    _emailController.text,
                    style: getRegularStyle(
                      color: ColorManager.primary.withValues(alpha: .5),
                      fontSize: FontSize.s14,
                    ),
                  ),
                SizedBox(height: AppSize.s18.h),
                BuildTextField(
                  borderBackgroundColor:
                      ColorManager.primary.withValues(alpha: .5),
                  readOnly: isFullNameReadOnly,
                  backgroundColor: ColorManager.white,
                  hint: 'Enter your full name',
                  label: 'Full Name',
                  controller: _nameController,
                  labelTextStyle: getMediumStyle(
                    color: ColorManager.primary,
                    fontSize: FontSize.s18,
                  ),
                  suffixIcon: IconButton(
                    icon: SvgPicture.asset(SvgAssets.edit),
                    onPressed: () {
                      setState(() {
                        isFullNameReadOnly = !isFullNameReadOnly;
                      });
                    },
                  ),
                  textInputType: TextInputType.text,
                  validation: AppValidators.validateFullName,
                  hintTextStyle: getRegularStyle(color: ColorManager.primary)
                      .copyWith(fontSize: 16.sp),
                ),
                SizedBox(height: AppSize.s18.h),
                BuildTextField(
                  borderBackgroundColor:
                      ColorManager.primary.withValues(alpha: .5),
                  readOnly: isEmailReadOnly,
                  backgroundColor: ColorManager.white,
                  hint: 'Enter your email address',
                  label: 'E-mail address',
                  controller: _emailController,
                  labelTextStyle: getMediumStyle(
                    color: ColorManager.primary,
                    fontSize: FontSize.s18,
                  ),
                  suffixIcon: IconButton(
                    icon: SvgPicture.asset(SvgAssets.edit),
                    onPressed: () {
                      setState(() {
                        isEmailReadOnly = !isEmailReadOnly;
                      });
                    },
                  ),
                  textInputType: TextInputType.emailAddress,
                  validation: AppValidators.validateEmail,
                  hintTextStyle: getRegularStyle(color: ColorManager.primary)
                      .copyWith(fontSize: 16.sp),
                ),
                SizedBox(height: AppSize.s18.h),
                BuildTextField(
                  controller: _phoneController,
                  borderBackgroundColor:
                      ColorManager.primary.withValues(alpha: .5),
                  readOnly: isMobileNumberReadOnly,
                  backgroundColor: ColorManager.white,
                  hint: 'Enter your mobile no.',
                  label: 'Your mobile number',
                  labelTextStyle: getMediumStyle(
                    color: ColorManager.primary,
                    fontSize: FontSize.s18,
                  ),
                  suffixIcon: IconButton(
                    icon: SvgPicture.asset(SvgAssets.edit),
                    onPressed: () {
                      setState(() {
                        isMobileNumberReadOnly = !isMobileNumberReadOnly;
                      });
                    },
                  ),
                  textInputType: TextInputType.phone,
                  validation: (val) => (val == null || val.trim().isEmpty)
                      ? null
                      : AppValidators.validatePhoneNumber(val),
                  hintTextStyle: getRegularStyle(color: ColorManager.primary)
                      .copyWith(fontSize: 16.sp),
                ),
                SizedBox(height: AppSize.s18.h),
                BuildTextField(
                  controller: _addressController,
                  borderBackgroundColor:
                      ColorManager.primary.withValues(alpha: .5),
                  readOnly: isAddressReadOnly,
                  backgroundColor: ColorManager.white,
                  hint: 'Enter your address',
                  label: 'Your Address',
                  labelTextStyle: getMediumStyle(
                    color: ColorManager.primary,
                    fontSize: FontSize.s18,
                  ),
                  suffixIcon: IconButton(
                    icon: SvgPicture.asset(SvgAssets.edit),
                    onPressed: () {
                      setState(() {
                        isAddressReadOnly = !isAddressReadOnly;
                      });
                    },
                  ),
                  textInputType: TextInputType.streetAddress,
                  validation: AppValidators.validateFullName,
                  hintTextStyle: getRegularStyle(color: ColorManager.primary)
                      .copyWith(fontSize: 16.sp),
                ),
                SizedBox(height: AppSize.s28.h),
                if (hasEditableField) ...[
                  SizedBox(
                    width: double.infinity,
                    child: CustomElevatedButton(
                      label: 'Save Changes',
                      onTap: _saveChanges,
                    ),
                  ),
                  SizedBox(height: AppSize.s16.h),
                ],
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _logout,
                    icon: Icon(Icons.logout_rounded, color: ColorManager.error),
                    label: Text(
                      'Sign Out',
                      style: getSemiBoldStyle(
                        color: ColorManager.error,
                        fontSize: 16.sp,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      side: BorderSide(color: ColorManager.error),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 32.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
