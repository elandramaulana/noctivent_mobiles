// pages/login_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controller/login_controller.dart';
import '../services/auth_service.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LoginController>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Obx(
          () => SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 60.h),

                // Logo or App Name
                Center(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/app.png',
                        height: 200.h,
                        width: 200.w,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.app_registration, size: 80.sp),
                      ),
                      Text(
                        controller.isLoginMode.value
                            ? 'Welcome back!'
                            : 'Create your account',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 50.h),

                // Form
                controller.isLoginMode.value
                    ? _buildLoginForm(controller)
                    : _buildRegisterForm(controller),

                SizedBox(height: 32.h),

                // Submit Button
                Obx(
                  () => Container(
                    width: double.infinity,
                    height: 50.h,
                    child: ElevatedButton(
                      onPressed: AuthService.instance.isLoading.value
                          ? null
                          : () {
                              if (controller.isLoginMode.value) {
                                controller.login();
                              } else {
                                controller.register();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      child: AuthService.instance.isLoading.value
                          ? SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              controller.isLoginMode.value
                                  ? 'Login'
                                  : 'Register',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                // Toggle Mode
                Center(
                  child: TextButton(
                    onPressed: controller.toggleMode,
                    child: RichText(
                      text: TextSpan(
                        text: controller.isLoginMode.value
                            ? "Don't have an account? "
                            : "Already have an account? ",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14.sp,
                        ),
                        children: [
                          TextSpan(
                            text: controller.isLoginMode.value
                                ? 'Sign Up'
                                : 'Login',
                            style: TextStyle(
                              color: Colors.blue.shade600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 50.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm(LoginController controller) {
    return Form(
      key: controller.loginFormKey,
      child: Column(
        children: [
          _buildTextField(
            controller: controller.emailController,
            label: 'Email',
            hint: 'Enter your email',
            validator: controller.validateEmail,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
          ),
          SizedBox(height: 16.h),
          _buildTextField(
            controller: controller.passwordController,
            label: 'Password',
            hint: 'Enter your password',
            validator: controller.validatePassword,
            isPassword: true,
            isPasswordHidden: controller.isPasswordHidden.value,
            onTogglePassword: controller.togglePasswordVisibility,
            prefixIcon: Icons.lock_outline,
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(LoginController controller) {
    return Form(
      key: controller.registerFormKey,
      child: Column(
        children: [
          _buildTextField(
            controller: controller.nameController,
            label: 'Full Name',
            hint: 'Enter your full name',
            validator: controller.validateName,
            prefixIcon: Icons.person_outline,
          ),
          SizedBox(height: 16.h),
          _buildTextField(
            controller: controller.emailController,
            label: 'Email',
            hint: 'Enter your email',
            validator: controller.validateEmail,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
          ),
          SizedBox(height: 16.h),
          _buildTextField(
            controller: controller.passwordController,
            label: 'Password',
            hint: 'Enter your password',
            validator: controller.validatePassword,
            isPassword: true,
            isPasswordHidden: controller.isPasswordHidden.value,
            onTogglePassword: controller.togglePasswordVisibility,
            prefixIcon: Icons.lock_outline,
          ),
          SizedBox(height: 16.h),
          _buildTextField(
            controller: controller.confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Confirm your password',
            validator: controller.validateConfirmPassword,
            isPassword: true,
            isPasswordHidden: controller.isConfirmPasswordHidden.value,
            onTogglePassword: controller.toggleConfirmPasswordVisibility,
            prefixIcon: Icons.lock_outline,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool isPassword = false,
    bool isPasswordHidden = false,
    VoidCallback? onTogglePassword,
    IconData? prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          obscureText: isPassword ? isPasswordHidden : false,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: Colors.grey.shade500)
                : null,
            suffixIcon: isPassword
                ? IconButton(
                    onPressed: onTogglePassword,
                    icon: Icon(
                      isPasswordHidden
                          ? Icons.vibration_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.grey.shade500,
                    ),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.red.shade400),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: Colors.red.shade400, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 16.h,
            ),
          ),
        ),
      ],
    );
  }
}
