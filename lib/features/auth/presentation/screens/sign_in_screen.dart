import 'package:ecommerce_app/core/resources/assets_manager.dart';
import 'package:ecommerce_app/core/resources/color_manager.dart';
import 'package:ecommerce_app/core/resources/font_manager.dart';
import 'package:ecommerce_app/core/resources/styles_manager.dart';
import 'package:ecommerce_app/core/resources/values_manager.dart';
import 'package:ecommerce_app/core/routes_manager/routes.dart';
import 'package:ecommerce_app/core/service/snackbar_service.dart';
import 'package:ecommerce_app/core/widget/custom_elevated_button.dart';
import 'package:ecommerce_app/core/widget/main_text_field.dart';
import 'package:ecommerce_app/core/widget/validators.dart';
import 'package:ecommerce_app/features/auth/presentation/manager/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController =
      TextEditingController(text: "hossambakry200@gmail.com");
  final TextEditingController _passwordController =
      TextEditingController(text: "Asdf@123");

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showForgotPasswordDialog(BuildContext screenContext) {
    final resetEmailController =
        TextEditingController(text: _emailController.text);
    final dialogFormKey = GlobalKey<FormState>();

    showDialog(
      context: screenContext,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Reset Password',
          style: getSemiBoldStyle(
            color: ColorManager.primary,
            fontSize: FontSize.s18,
          ),
        ),
        content: Form(
          key: dialogFormKey,
          child: TextFormField(
            controller: resetEmailController,
            keyboardType: TextInputType.emailAddress,
            validator: AppValidators.validateEmail,
            decoration: const InputDecoration(
              hintText: 'Enter your email address',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.primary,
              foregroundColor: ColorManager.white,
            ),
            onPressed: () {
              if (dialogFormKey.currentState!.validate()) {
                final email = resetEmailController.text.trim();
                Navigator.pop(dialogContext);
                screenContext
                    .read<AuthBloc>()
                    .add(ForgotPasswordEvent(email: email));
              }
            },
            child: const Text('Send Code'),
          ),
        ],
      ),
    ).then((_) => resetEmailController.dispose());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is LoadingState) {
          EasyLoading.show();
        } else if (state is SuccessState) {
          EasyLoading.dismiss();
          SnackBarService.showSuccessMessage("Login successful!");
          Navigator.pushNamedAndRemoveUntil(
              context, Routes.mainRoute, (route) => false);
        } else if (state is ForgotPasswordSuccessState) {
          EasyLoading.dismiss();
          SnackBarService.showSuccessMessage(state.message);
        } else if (state is ErrorState) {
          EasyLoading.dismiss();
          SnackBarService.showErrorMessage(state.errorMessage);
        }
      },
      child: Scaffold(
        backgroundColor: ColorManager.primary,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppPadding.p20),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: AppSize.s40.h),
                    Center(child: SvgPicture.asset(SvgAssets.routeLogo)),
                    SizedBox(height: AppSize.s40.h),
                    Text(
                      'Welcome Back To Route',
                      style: getBoldStyle(color: ColorManager.white)
                          .copyWith(fontSize: FontSize.s24.sp),
                    ),
                    Text(
                      'Please sign in with your mail',
                      style: getLightStyle(color: ColorManager.white)
                          .copyWith(fontSize: FontSize.s16.sp),
                    ),
                    SizedBox(height: AppSize.s50.h),
                    BuildTextField(
                      controller: _emailController,
                      backgroundColor: ColorManager.white,
                      hint: 'enter your email address',
                      label: 'E-mail address',
                      textInputType: TextInputType.emailAddress,
                      validation: AppValidators.validateEmail,
                    ),
                    SizedBox(height: AppSize.s28.h),
                    BuildTextField(
                      controller: _passwordController,
                      hint: 'enter your password',
                      backgroundColor: ColorManager.white,
                      label: 'Password',
                      validation: AppValidators.validatePassword,
                      isObscured: true,
                      textInputType: TextInputType.text,
                    ),
                    SizedBox(height: AppSize.s8.h),
                    Row(
                      children: [
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _showForgotPasswordDialog(context),
                          child: Text(
                            'Forget password?',
                            style: getMediumStyle(color: ColorManager.white)
                                .copyWith(fontSize: FontSize.s18.sp),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSize.s50.h),
                    Center(
                      child: SizedBox(
                        width: double.infinity,
                        child: CustomElevatedButton(
                          isStadiumBorder: false,
                          label: 'Login',
                          backgroundColor: ColorManager.white,
                          textStyle: getBoldStyle(
                              color: ColorManager.primary,
                              fontSize: AppSize.s18),
                          onTap: () {
                            if (_formKey.currentState!.validate()) {
                              context.read<AuthBloc>().add(
                                    SignInEvent(
                                      email: _emailController.text.trim(),
                                      password: _passwordController.text,
                                    ),
                                  );
                            }
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Don’t have an account?',
                          style: getSemiBoldStyle(color: ColorManager.white)
                              .copyWith(fontSize: FontSize.s16.sp),
                        ),
                        SizedBox(width: AppSize.s8.w),
                        GestureDetector(
                          onTap: () =>
                              Navigator.pushNamed(context, Routes.signUpRoute),
                          child: Text(
                            'Create Account',
                            style: getBoldStyle(color: ColorManager.white)
                                .copyWith(
                              fontSize: FontSize.s16.sp,
                              decoration: TextDecoration.underline,
                              decorationColor: ColorManager.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
