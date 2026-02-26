import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:noctivent_mobile/controller/home_controller.dart';
import 'package:noctivent_mobile/controller/tab_controller.dart';
import 'package:noctivent_mobile/widgets/tab_bar_widget.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final tabController = Get.find<BottomTabController>();
    tabController.setTabIndex(1);
    return GetBuilder<HomeController>(
      builder: (controller) => Scaffold(
        backgroundColor:
            // controller.isWindowOpen
            //     ? (controller.isDayTime
            //           ? const Color(0xFFFFF3E0) // Light orange background for day
            //           : const Color(0xFFF3E3FD)) // Light blue background for night
            //     :
            Colors.white, // Default white when window is closed
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                _buildHeader(),
                SizedBox(height: 20.h),
                Expanded(child: _buildWeatherCard()),
                SizedBox(height: 20.h),
                // _buildWindowToggle(),
                SizedBox(height: 30.h),
                _buildBottomNavigation(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', height: 180.h, width: 180.w),
          ],
        ),
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left side: Energy Saving & RCD
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Energy Saving
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: Colors.green.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: controller.isLoadingEnergySaving.value
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16.w,
                                height: 16.h,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.green,
                                  ),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                'Loading...',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.eco,
                                color: Colors.green.shade600,
                                size: 18.sp,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                '${controller.energySaving.value.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade700,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'saved',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.green.shade600,
                                ),
                              ),
                            ],
                          ),
                  ),

                  SizedBox(height: 8.h),

                  // Reduced Cooling Demand (RCD)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: Colors.blue.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: controller.isLoadingRCD.value
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16.w,
                                height: 16.h,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.blue,
                                  ),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                'Loading...',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.ac_unit,
                                color: Colors.blue.shade600,
                                size: 18.sp,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                '${controller.reducedCoolingDemand.value.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'RCD',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.blue.shade600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),

              // Right side: Date and Time
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    controller.currentDate.value,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    controller.currentTime.value,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherCard() {
    return GetBuilder<HomeController>(
      builder: (controller) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: controller.isDayTime
                ? [
                    const Color(0xFFFF9800), // Orange
                    const Color(0xFFFF5722), // Deep Orange
                    const Color(0xFFE65100), // Dark Orange
                  ]
                : [
                    const Color(0xFF64B5F6), // Light Blue
                    const Color.fromARGB(255, 52, 138, 209), // Blue
                    const Color.fromARGB(255, 3, 64, 124), // Dark Blue
                  ],
          ),
          borderRadius: BorderRadius.circular(24.r),
          border:
              // controller.isWindowOpen
              //     ? Border.all(
              //         color: controller.isDayTime
              //             ? const Color(0xFFFF5722) // Orange border
              //             : const Color(0xFF2196F3), // Blue border
              //         width: 3.w,
              //       )
              //     :
              null,
        ),
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  controller.isDayTime
                      ? Image.asset(
                          'assets/thermometer2.png',
                          height: 80.h,
                          width: 80.w,
                        )
                      : Image.asset(
                          'assets/thermometer.png',
                          height: 80.h,
                          width: 80.w,
                        ),
                  Obx(
                    () => Text(
                      '${controller.humidity.value.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(
                    () => Text(
                      controller.temperature.value.toStringAsFixed(0),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 120.sp,
                        fontWeight: FontWeight.w500,
                        height: 1.0,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 12.h),
                    child: Text(
                      '°C',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Obx(
                () => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      controller.location.value,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      controller.subLocation.value,
                      style: TextStyle(color: Colors.white70, fontSize: 16.sp),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildWindowToggle() {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           GetBuilder<HomeController>(
  //             builder: (controller) => Obx(
  //               () => GestureDetector(
  //                 onTap: controller.isToggling.value
  //                     ? null
  //                     : controller.toggleVentilation,
  //                 child: AnimatedContainer(
  //                   duration: const Duration(milliseconds: 300),
  //                   width: 60.w,
  //                   height: 30.h,
  //                   decoration: BoxDecoration(
  //                     borderRadius: BorderRadius.circular(15.r),
  //                     color: controller.isWindowOpen
  //                         ? const Color(0xFF4CAF50)
  //                         : Colors.grey[300],
  //                     boxShadow: [
  //                       BoxShadow(
  //                         color: controller.isWindowOpen
  //                             ? const Color(0xFF4CAF50).withOpacity(0.3)
  //                             : Colors.grey.withOpacity(0.2),
  //                         blurRadius: 8.r,
  //                         offset: Offset(0, 2.h),
  //                       ),
  //                     ],
  //                   ),
  //                   child: Stack(
  //                     children: [
  //                       AnimatedAlign(
  //                         duration: const Duration(milliseconds: 200),
  //                         alignment: controller.isWindowOpen
  //                             ? Alignment.centerRight
  //                             : Alignment.centerLeft,
  //                         child: Container(
  //                           width: 26.w,
  //                           height: 26.h,
  //                           margin: EdgeInsets.all(2.r),
  //                           decoration: BoxDecoration(
  //                             shape: BoxShape.circle,
  //                             color: Colors.white,
  //                             boxShadow: [
  //                               BoxShadow(
  //                                 color: Colors.black.withOpacity(0.2),
  //                                 blurRadius: 4.r,
  //                                 offset: Offset(0, 2.h),
  //                               ),
  //                             ],
  //                           ),
  //                           child: controller.isToggling.value
  //                               ? Padding(
  //                                   padding: EdgeInsets.all(6.r),
  //                                   child: CircularProgressIndicator(
  //                                     strokeWidth: 2.w,
  //                                     valueColor:
  //                                         const AlwaysStoppedAnimation<Color>(
  //                                           Color(0xFF4CAF50),
  //                                         ),
  //                                   ),
  //                                 )
  //                               : Icon(
  //                                   controller.isWindowOpen
  //                                       ? Icons.window
  //                                       : Icons.window_outlined,
  //                                   size: 16.sp,
  //                                   color: controller.isWindowOpen
  //                                       ? const Color(0xFF4CAF50)
  //                                       : Colors.grey[600],
  //                                 ),
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //       SizedBox(height: 8.h),
  //       GetBuilder<HomeController>(
  //         builder: (controller) => Obx(
  //           () => Column(
  //             children: [
  //               Text(
  //                 controller.isWindowOpen ? 'Window OPEN' : 'Window CLOSED',
  //                 style: TextStyle(
  //                   fontSize: 14.sp,
  //                   fontWeight: FontWeight.w600,
  //                   color: controller.isWindowOpen
  //                       ? const Color(0xFF4CAF50)
  //                       : Colors.grey[600],
  //                 ),
  //               ),
  //               SizedBox(height: 2.h),
  //               Text(
  //                 'Angle: ${controller.windowAngle.toStringAsFixed(3)} rad',
  //                 style: TextStyle(
  //                   fontSize: 11.sp,
  //                   color: Colors.grey[600],
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //               ),
  //               SizedBox(height: 4.h),
  //               Row(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   Container(
  //                     width: 8.w,
  //                     height: 8.h,
  //                     decoration: BoxDecoration(
  //                       shape: BoxShape.circle,
  //                       color: controller.isFirebaseConnected.value
  //                           ? Colors.green
  //                           : Colors.red,
  //                     ),
  //                   ),
  //                   SizedBox(width: 6.w),
  //                   Text(
  //                     controller.isFirebaseConnected.value
  //                         ? 'Connected • ${controller.getFormattedLastUpdate()}'
  //                         : 'Disconnected',
  //                     style: TextStyle(
  //                       fontSize: 11.sp,
  //                       color: Colors.grey[500],
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildBottomNavigation() {
    return const BottomTabBar();
  }
}
