// binding/login_binding.dart
import 'package:get/get.dart';
import '../controller/login_controller.dart';
import '../services/auth_service.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    // Put AuthService if not already initialized
    if (!Get.isRegistered<AuthService>()) {
      Get.put(AuthService());
    }

    // Put LoginController
    Get.lazyPut<LoginController>(() => LoginController());
  }
}
