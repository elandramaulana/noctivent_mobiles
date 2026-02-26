import 'package:get/get.dart';

class BottomTabController extends GetxController {
  // Observable untuk index tab yang aktif
  var selectedTabIndex = 1.obs; // Weather tab selected by default

  // List tab items dengan route yang sesuai dengan AppPages
  final List<TabItem> tabItems = [
    TabItem(title: 'Profile', index: 0, route: '/profile'),
    TabItem(
      title: 'Weather',
      index: 1,
      route: '/home',
    ), // Sesuaikan dengan AppPages
    TabItem(title: 'Summary', index: 2, route: '/summary'),
  ];

  @override
  void onInit() {
    super.onInit();
    // Initialize dengan Weather tab
    selectedTabIndex.value = 1;
  }

  /// Method untuk mengubah tab dan pindah halaman
  void changeTab(int index) {
    if (index >= 0 &&
        index < tabItems.length &&
        selectedTabIndex.value != index) {
      selectedTabIndex.value = index;
      _onTabChanged(index);

      // Navigate ke halaman yang sesuai
      String route = tabItems[index].route;
      Get.offNamed(route);
    }
  }

  /// Method untuk set tab tanpa navigasi (untuk sinkronisasi dari luar)
  void setTabIndex(int index) {
    if (index >= 0 && index < tabItems.length) {
      selectedTabIndex.value = index;
    }
  }

  /// Method untuk mendapatkan tab yang aktif
  TabItem get currentTab => tabItems[selectedTabIndex.value];

  /// Method untuk mengecek apakah tab tertentu aktif
  bool isTabActive(int index) => selectedTabIndex.value == index;

  /// Method yang dipanggil ketika tab berubah
  void _onTabChanged(int newIndex) {
    // Analytics tracking atau logika lain
    print('Tab changed to: ${tabItems[newIndex].title}');

    // Trigger action berdasarkan tab
    switch (newIndex) {
      case 0:
        _onProfileTabSelected();
        break;
      case 1:
        _onWeatherTabSelected();
        break;
      case 2:
        _onSummaryTabSelected();
        break;
    }
  }

  /// Actions untuk setiap tab
  void _onProfileTabSelected() {
    // Logika khusus untuk Profile tab
    print('Profile tab selected');
  }

  void _onWeatherTabSelected() {
    // Logika khusus untuk Weather tab
    print('Weather tab selected');
  }

  void _onSummaryTabSelected() {
    // Logika khusus untuk Summary tab
    print('Summary tab selected');
  }

  /// Method untuk navigasi ke tab tertentu dari luar
  void navigateToProfile() => changeTab(0);
  void navigateToWeather() => changeTab(1);
  void navigateToSummary() => changeTab(2);

  /// Method untuk mendapatkan route berdasarkan index
  String getRouteByIndex(int index) {
    if (index >= 0 && index < tabItems.length) {
      return tabItems[index].route;
    }
    return '/home'; // default route (sesuaikan dengan AppPages)
  }
}

/// Model untuk tab item
class TabItem {
  final String title;
  final int index;
  final String route;
  final String? icon;

  TabItem({
    required this.title,
    required this.index,
    required this.route,
    this.icon,
  });
}
