import 'package:get/get.dart';
import 'package:noctivent_mobile/controller/tab_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BottomTabController>(() => BottomTabController());
    // Tambahkan controller khusus profile jika diperlukan
  }
}
