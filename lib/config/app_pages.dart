// config/app_pages.dart
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:noctivent_mobile/binding/home_binding.dart';
import 'package:noctivent_mobile/binding/profile_binding.dart';
import 'package:noctivent_mobile/binding/summary_binding.dart';
import 'package:noctivent_mobile/binding/login_binding.dart';
import 'package:noctivent_mobile/pages/home_page.dart';
import 'package:noctivent_mobile/pages/login_view.dart';
import 'package:noctivent_mobile/pages/profile_page.dart';
import 'package:noctivent_mobile/pages/summary_page.dart';
import 'package:noctivent_mobile/pages/splash_page.dart';

class AppPages {
  static const initial = '/splash'; // Changed to splash first

  static final routes = [
    GetPage(name: '/splash', page: () => const SplashView()),
    GetPage(
      name: '/login',
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: '/home',
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: '/profile',
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: '/summary',
      page: () => const SummaryView(),
      binding: SummaryBinding(),
    ),
  ];
}
