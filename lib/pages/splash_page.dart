// pages/splash_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Wait for AuthService to be ready
      await Future.delayed(const Duration(seconds: 2));

      final authService = AuthService.instance;

      // Wait for auth service initialization
      while (!authService.isInitialized.value) {
        await Future.delayed(const Duration(milliseconds: 100));
      }

      // Handle initial routing
      await authService.handleInitialRoute();
    } catch (e) {
      print('Error during app initialization: $e');
      // Fallback to login
      Get.offAllNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Container(
              width: 100.w,
              height: 100.h,
              decoration: BoxDecoration(
                color: Colors.blue.shade600,
                borderRadius: BorderRadius.circular(25.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.shade200,
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/app.png',
                height: 200.h,
                width: 200.w,
                errorBuilder: (context, error, stackTrace) =>
                    Icon(Icons.app_registration, size: 80.sp),
              ),
            ),

            SizedBox(height: 32.h),

            // App Name
            Text(
              'Noctivent',
              style: TextStyle(
                fontSize: 32.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            SizedBox(height: 16.h),

            // Loading indicator
            SizedBox(
              width: 30.w,
              height: 30.h,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: Colors.blue.shade600,
              ),
            ),

            SizedBox(height: 16.h),

            // Loading text
            Text(
              'Loading...',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
