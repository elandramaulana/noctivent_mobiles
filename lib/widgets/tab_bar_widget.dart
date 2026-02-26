import 'package:flutter/material.dart' hide TabController;
import 'package:get/get.dart';

import '../controller/tab_controller.dart';

class BottomTabBar extends GetView<BottomTabController> {
  const BottomTabBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: controller.tabItems.map((tabItem) {
            return _buildTabItem(tabItem);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabItem(TabItem tabItem) {
    final isSelected = controller.isTabActive(tabItem.index);

    return GestureDetector(
      onTap: () => controller.changeTab(tabItem.index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isSelected
              ? const Color(0xFF2196F3).withOpacity(0.1)
              : Colors.transparent,
        ),
        child: Text(
          tabItem.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? const Color(0xFF2196F3) : Colors.grey,
          ),
        ),
      ),
    );
  }
}
