import 'package:get/get.dart';
import 'package:noctivent_mobile/controller/home_controller.dart';
import 'package:noctivent_mobile/services/firebase_service.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<FirebaseService>(() => FirebaseService());
  }
}
