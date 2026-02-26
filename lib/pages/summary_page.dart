// lib/views/summary_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:noctivent_mobile/controller/summary_controller.dart';
import 'package:noctivent_mobile/controller/tab_controller.dart';
import 'package:noctivent_mobile/widgets/tab_bar_widget.dart';

class SummaryView extends StatelessWidget {
  const SummaryView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final tabController = Get.find<BottomTabController>();
    tabController.setTabIndex(2);

    final summaryController = Get.put(SummaryController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
              child: _buildHeader(summaryController),
            ),
            SizedBox(height: 20.h),

            Expanded(
              child: Obx(() {
                if (summaryController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatisticsCard(summaryController),
                      SizedBox(height: 20.h),

                      _buildFiltersSection(summaryController),
                      SizedBox(height: 20.h),

                      _buildDataTable(summaryController),
                      SizedBox(height: 20.h),

                      _buildPagination(summaryController),

                      SizedBox(height: 100.h),
                    ],
                  ),
                );
              }),
            ),

            const BottomTabBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(SummaryController controller) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Night Cooling Data',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              Obx(
                () => Text(
                  'Last update: ${controller.formatLastUpdate()}',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                ),
              ),
              Obx(
                () => Text(
                  controller.getFilterInfo(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => controller.refreshData(),
          icon: Icon(Icons.refresh, size: 24.sp),
          color: const Color(0xFF3498DB),
        ),
      ],
    );
  }

  Widget _buildStatisticsCard(SummaryController controller) {
    return Obx(() {
      final stats = controller.getStatistics();
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistics',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C3E50),
              ),
            ),
            SizedBox(height: 12.h),

            // Window Status
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total Entries',
                    stats['totalEntries'].toString(),
                  ),
                ),
                Expanded(
                  child: _buildStatItem('Open', stats['openCount'].toString()),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Close',
                    stats['closeCount'].toString(),
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Partial',
                    stats['partialCount'].toString(),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),

            // Indoor Averages
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Indoor Avg',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[900],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatItem(
                          'Temp',
                          '${stats['avgIndoorTemp'].toStringAsFixed(1)}°C',
                        ),
                      ),
                      Expanded(
                        child: _buildStatItem(
                          'Humidity',
                          '${stats['avgIndoorHumidity'].toStringAsFixed(1)}%',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),

            // Outdoor Averages
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Outdoor Avg',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[900],
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatItem(
                          'Temp',
                          '${stats['avgOutdoorTemp'].toStringAsFixed(1)}°C',
                        ),
                      ),
                      Expanded(
                        child: _buildStatItem(
                          'Humidity',
                          '${stats['avgOutdoorHumidity'].toStringAsFixed(1)}%',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),

            // Window Angle
            _buildStatItem(
              'Avg Window Angle',
              '${stats['avgWindowAngle'].toStringAsFixed(3)} rad',
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10.sp, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2C3E50),
          ),
        ),
      ],
    );
  }

  Widget _buildFiltersSection(SummaryController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with data count
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Filters',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2C3E50),
              ),
            ),
            Obx(
              () => Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.dataset, size: 14.sp, color: Colors.blue[700]),
                    SizedBox(width: 4.w),
                    Text(
                      '${controller.filteredData.length}',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),

        // Search Bar
        TextField(
          decoration: InputDecoration(
            hintText: 'Search by date, hour, or status...',
            hintStyle: TextStyle(fontSize: 14.sp, color: Colors.grey[400]),
            prefixIcon: Icon(
              Icons.search,
              size: 20.sp,
              color: Colors.grey[600],
            ),
            suffixIcon: Obx(
              () => controller.searchQuery.value.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, size: 18.sp),
                      onPressed: () => controller.setSearchQuery(''),
                    )
                  : SizedBox.shrink(),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.r),
              borderSide: BorderSide(color: Colors.blue[400]!, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 12.h,
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          style: TextStyle(fontSize: 14.sp),
          onChanged: (value) => controller.setSearchQuery(value),
        ),
        SizedBox(height: 16.h),

        // Date Range Section
        Text(
          'Date Range',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            Obx(
              () => _buildFilterChip(
                label: 'Today',
                icon: Icons.today,
                isSelected: controller.filterMode.value == FilterMode.today,
                selectedColor: Colors.blue,
                onTap: () => controller.loadTodayData(),
              ),
            ),
            Obx(
              () => _buildFilterChip(
                label: 'All Data',
                icon: Icons.calendar_view_month,
                isSelected: controller.filterMode.value == FilterMode.all,
                selectedColor: Colors.indigo,
                onTap: () => controller.loadAllData(),
              ),
            ),
            Obx(
              () => _buildFilterChip(
                label:
                    controller.filterMode.value == FilterMode.custom &&
                        controller.selectedDate.value.isNotEmpty
                    ? _formatDateShort(controller.selectedDate.value)
                    : 'Custom Date',
                icon: Icons.calendar_today,
                isSelected: controller.filterMode.value == FilterMode.custom,
                selectedColor: Colors.purple,
                onTap: () => _showDatePicker(Get.context!),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),

        // Window Status Section
        Text(
          'Window Status',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            Obx(
              () => _buildFilterChip(
                label: 'All Status',
                icon: Icons.all_inclusive,
                isSelected:
                    controller.windowStatusFilter.value ==
                    WindowStatusFilter.all,
                selectedColor: Colors.grey,
                onTap: () =>
                    controller.setWindowStatusFilter(WindowStatusFilter.all),
              ),
            ),
            Obx(
              () => _buildFilterChip(
                label: 'Open',
                icon: Icons.check_circle_outline,
                isSelected:
                    controller.windowStatusFilter.value ==
                    WindowStatusFilter.open,
                selectedColor: Colors.green,
                onTap: () =>
                    controller.setWindowStatusFilter(WindowStatusFilter.open),
              ),
            ),
            Obx(
              () => _buildFilterChip(
                label: 'Close',
                icon: Icons.cancel_outlined,
                isSelected:
                    controller.windowStatusFilter.value ==
                    WindowStatusFilter.close,
                selectedColor: Colors.red,
                onTap: () =>
                    controller.setWindowStatusFilter(WindowStatusFilter.close),
              ),
            ),
            Obx(
              () => _buildFilterChip(
                label: 'Partial',
                icon: Icons.remove_circle_outline,
                isSelected:
                    controller.windowStatusFilter.value ==
                    WindowStatusFilter.partial,
                selectedColor: Colors.orange,
                onTap: () => controller.setWindowStatusFilter(
                  WindowStatusFilter.partial,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),

        // Actions Row
        Row(
          children: [
            // Clear Filters
            Obx(() {
              bool hasActiveFilters =
                  controller.windowStatusFilter.value !=
                      WindowStatusFilter.all ||
                  controller.searchQuery.value.isNotEmpty;

              return Expanded(
                child: OutlinedButton.icon(
                  onPressed: hasActiveFilters
                      ? () => controller.clearFilters()
                      : null,
                  icon: Icon(Icons.clear_all, size: 16.sp),
                  label: Text(
                    'Clear Filters',
                    style: TextStyle(fontSize: 13.sp),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: hasActiveFilters
                        ? Colors.red
                        : Colors.grey,
                    side: BorderSide(
                      color: hasActiveFilters
                          ? Colors.red[300]!
                          : Colors.grey[300]!,
                    ),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                  ),
                ),
              );
            }),

            SizedBox(width: 12.w),

            // Sort Order Toggle
            Obx(
              () => OutlinedButton.icon(
                onPressed: () => controller.toggleSortOrder(),
                icon: Icon(
                  controller.sortDescending.value
                      ? Icons.arrow_downward
                      : Icons.arrow_upward,
                  size: 16.sp,
                ),
                label: Text(
                  controller.sortDescending.value ? 'Newest' : 'Oldest',
                  style: TextStyle(fontSize: 13.sp),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue[700],
                  side: BorderSide(color: Colors.blue[300]!),
                  padding: EdgeInsets.symmetric(
                    vertical: 10.h,
                    horizontal: 12.w,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Helper: Custom Filter Chip
  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required Color selectedColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected
              ? selectedColor.withOpacity(0.15)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected ? selectedColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16.sp,
              color: isSelected ? selectedColor : Colors.grey[600],
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? selectedColor : Colors.grey[700],
              ),
            ),
            if (isSelected) ...[
              SizedBox(width: 4.w),
              Icon(Icons.check, size: 14.sp, color: selectedColor),
            ],
          ],
        ),
      ),
    );
  }

  // Helper: Date Picker
  Future<void> _showDatePicker(BuildContext context) async {
    final controller = Get.find<SummaryController>();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.selectedDate.value.isNotEmpty
          ? DateFormat('yyyy-MM-dd').parse(controller.selectedDate.value)
          : DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.purple,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      controller.loadDataByDate(picked);
    }
  }

  // Helper: Format Date Short
  String _formatDateShort(String dateStr) {
    try {
      final date = DateFormat('yyyy-MM-dd').parse(dateStr);
      return DateFormat('dd MMM').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildDataTable(SummaryController controller) {
    return Obx(() {
      final paginatedData = controller.getPaginatedData();

      if (paginatedData.isEmpty) {
        return Container(
          padding: EdgeInsets.all(32.w),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.inbox, size: 64.sp, color: Colors.grey),
                SizedBox(height: 16.h),
                Text(
                  'No data available',
                  style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Data Records',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              TextButton.icon(
                onPressed: () => controller.toggleSortOrder(),
                icon: Icon(
                  controller.sortDescending.value
                      ? Icons.arrow_downward
                      : Icons.arrow_upward,
                  size: 16.sp,
                ),
                label: Text('Sort', style: TextStyle(fontSize: 12.sp)),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // Scrollable table
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                children: [
                  // Table Header
                  Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 12.h,
                      horizontal: 8.w,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(8.r),
                      ),
                    ),
                    child: Row(
                      children: [
                        _buildHeaderCell('Date', 90.w),
                        _buildHeaderCell('Time', 70.w),
                        _buildHeaderCell('T_in (°C)', 70.w),
                        _buildHeaderCell('H_in (%)', 70.w),
                        _buildHeaderCell('T_out (°C)', 75.w),
                        _buildHeaderCell('H_out (%)', 75.w),
                        // _buildHeaderCell('Window', 70.w),
                        // _buildHeaderCell('Angle', 60.w),
                      ],
                    ),
                  ),

                  // Table Body
                  ...paginatedData.map((data) => _buildDataRow(data)).toList(),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildHeaderCell(String text, double width) {
    return Container(
      width: width,
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Text(
        text,
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.sp),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildDataRow(Map<String, dynamic> data) {
    final indoor = data['indoor'] ?? {};
    final outdoor = data['outdoor'] ?? {};
    final window = data['window'] ?? {};

    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          _buildDataCell(data['date'].toString(), 90.w),
          _buildDataCell(data['hour'].toString(), 70.w),
          _buildDataCell(
            indoor['avgTemperature']?.toStringAsFixed(1) ?? '0.0',
            70.w,
          ),
          _buildDataCell(
            indoor['avgHumidity']?.toStringAsFixed(1) ?? '0.0',
            70.w,
          ),
          _buildDataCell(
            outdoor['temperature']?.toStringAsFixed(1) ?? '0.0',
            75.w,
          ),
          _buildDataCell(
            outdoor['humidity']?.toStringAsFixed(1) ?? '0.0',
            75.w,
          ),
          // _buildStatusCell(window['status']?.toString() ?? 'close', 70.w),
          // _buildDataCell(window['angle']?.toStringAsFixed(3) ?? '0.000', 60.w),
        ],
      ),
    );
  }

  Widget _buildDataCell(String text, double width) {
    return Container(
      width: width,
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Text(
        text,
        style: TextStyle(fontSize: 10.sp),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildStatusCell(String status, double width) {
    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'open':
        bgColor = Colors.green[100]!;
        textColor = Colors.green[700]!;
        break;
      case 'close':
        bgColor = Colors.red[100]!;
        textColor = Colors.red[700]!;
        break;
      case 'partial':
        bgColor = Colors.orange[100]!;
        textColor = Colors.orange[700]!;
        break;
      default:
        bgColor = Colors.grey[100]!;
        textColor = Colors.grey[700]!;
    }

    return Container(
      width: width,
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Text(
          status.toUpperCase(),
          style: TextStyle(
            fontSize: 9.sp,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildPagination(SummaryController controller) {
    return Obx(() {
      if (controller.totalPages.value <= 1) return const SizedBox.shrink();

      return Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Previous Button
            IconButton(
              onPressed: controller.currentPage.value > 0
                  ? () => controller.previousPage()
                  : null,
              icon: Icon(Icons.chevron_left, size: 24.sp),
            ),

            // Page Numbers
            ...List.generate(controller.totalPages.value.clamp(0, 5), (index) {
              int pageIndex;
              if (controller.totalPages.value <= 5) {
                pageIndex = index;
              } else {
                int current = controller.currentPage.value;
                int total = controller.totalPages.value;

                if (current < 2) {
                  pageIndex = index;
                } else if (current >= total - 2) {
                  pageIndex = total - 5 + index;
                } else {
                  pageIndex = current - 2 + index;
                }
              }

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: GestureDetector(
                  onTap: () => controller.goToPage(pageIndex),
                  child: Container(
                    width: 32.w,
                    height: 32.h,
                    decoration: BoxDecoration(
                      color: controller.currentPage.value == pageIndex
                          ? const Color(0xFF3498DB)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: controller.currentPage.value == pageIndex
                            ? const Color(0xFF3498DB)
                            : Colors.grey[300]!,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${pageIndex + 1}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: controller.currentPage.value == pageIndex
                              ? Colors.white
                              : Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),

            // Next Button
            IconButton(
              onPressed:
                  controller.currentPage.value < controller.totalPages.value - 1
                  ? () => controller.nextPage()
                  : null,
              icon: Icon(Icons.chevron_right, size: 24.sp),
            ),
          ],
        ),
      );
    });
  }
}
