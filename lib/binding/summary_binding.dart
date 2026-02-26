import 'package:get/get.dart';
import 'package:noctivent_mobile/controller/summary_controller.dart';
import 'package:noctivent_mobile/controller/tab_controller.dart';

class SummaryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SummaryController>(() => SummaryController());
    Get.lazyPut<BottomTabController>(() => BottomTabController());

    // Tambahkan controller khusus summary jika diperlukan
  }
}
