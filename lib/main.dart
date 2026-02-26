// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'firebase_options.dart';
import 'package:noctivent_mobile/config/app_pages.dart';
import 'package:noctivent_mobile/controller/home_controller.dart';
import 'package:noctivent_mobile/controller/tab_controller.dart';
import 'package:noctivent_mobile/services/firebase_service.dart';
import 'package:noctivent_mobile/services/auth_service.dart';

void main() async {
  try {
    // Ensure Flutter binding is initialized
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize Firebase with proper error handling
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Initialize Firebase Service dengan proper async handling
    await initializeServices();

    runApp(const MyApp());
  } catch (e) {
    print('Error during app initialization: $e');
    // Fallback: run app without Firebase for now
    runApp(const MyApp());
  }
}

// Separate function untuk initialize services
// main.dart - Separate function untuk initialize services
Future<void> initializeServices() async {
  try {
    // Initialize Firebase Service
    final firebaseService = FirebaseService();
    Get.put(FirebaseService(), permanent: true);
    print('Firebase Service initialized successfully');

    // Initialize Auth Service
    Get.put<AuthService>(AuthService());
    print('Auth Service initialized successfully');
  } catch (e) {
    print('Error initializing services: $e');
    // Put dummy services jika gagal
    Get.put<FirebaseService>(FirebaseService());
    Get.put<AuthService>(AuthService());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // Design size berdasarkan design mockup Anda
      designSize: const Size(414, 896),

      // PENTING: Set ini ke true untuk memastikan inisialisasi yang tepat
      ensureScreenSize: true,

      // Minimum text adapt size
      minTextAdapt: true,

      // Split screen mode support
      splitScreenMode: true,

      // Use inherited MediaQuery - set ke false untuk menghindari konflik
      useInheritedMediaQuery: false,

      // Child widget yang akan di-render setelah ScreenUtil siap
      child: const MyAppContent(),
    );
  }
}

class MyAppContent extends StatefulWidget {
  const MyAppContent({super.key});

  @override
  State<MyAppContent> createState() => _MyAppContentState();
}

class _MyAppContentState extends State<MyAppContent> {
  @override
  void initState() {
    super.initState();
    // Tambahkan delay kecil untuk memastikan ScreenUtil sudah terinisialisasi
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Force rebuild setelah frame pertama selesai
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Noctivent',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'SF Pro Display',
        // Text theme dengan ScreenUtil scaling
        textTheme: TextTheme(
          headlineLarge: TextStyle(fontSize: 32.sp),
          headlineMedium: TextStyle(fontSize: 28.sp),
          headlineSmall: TextStyle(fontSize: 24.sp),
          titleLarge: TextStyle(fontSize: 22.sp),
          titleMedium: TextStyle(fontSize: 16.sp),
          titleSmall: TextStyle(fontSize: 14.sp),
          bodyLarge: TextStyle(fontSize: 16.sp),
          bodyMedium: TextStyle(fontSize: 14.sp),
          bodySmall: TextStyle(fontSize: 12.sp),
          labelLarge: TextStyle(fontSize: 14.sp),
          labelMedium: TextStyle(fontSize: 12.sp),
          labelSmall: TextStyle(fontSize: 11.sp),
        ),
      ),

      // Use getPages instead of home
      getPages: AppPages.routes,
      initialRoute: AppPages.initial,

      // Global controllers initialization
      initialBinding: BindingsBuilder(() {
        Get.put(BottomTabController());
        Get.lazyPut<HomeController>(() => HomeController());
      }),

      debugShowCheckedModeBanner: false,
    );
  }
}
