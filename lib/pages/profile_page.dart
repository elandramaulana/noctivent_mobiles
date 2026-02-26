import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:noctivent_mobile/controller/tab_controller.dart';
import 'package:noctivent_mobile/widgets/tab_bar_widget.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Set tab index saat masuk ke halaman ini
    final tabController = Get.find<BottomTabController>();
    tabController.setTabIndex(0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: 30.h),
              Expanded(child: _buildProfileContent()),
              SizedBox(height: 20.h),
              const BottomTabBar(),
            ],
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
          children: [
            Image.asset(
              'assets/logo.png', // Add your Noctivent logo here
              height: 24.h,
              width: 24.w,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.home, size: 24.sp),
            ),
            SizedBox(width: 8.w),
            Text(
              'Noctivent',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          'smart ventilation meets next energy savings',
          style: TextStyle(fontSize: 12.sp, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildProfileContent() {
    return Column(
      children: [
        CircleAvatar(
          radius: 50.r,
          backgroundColor: const Color(0xFF2196F3),
          child: Icon(Icons.person, size: 50.sp, color: Colors.white),
        ),
        SizedBox(height: 20.h),
        Text(
          'User Profile',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 30.h),
        _buildProfileItem(Icons.person_outline, 'Name', 'John Doe'),
        _buildProfileItem(Icons.email_outlined, 'Email', 'john@example.com'),
        _buildProfileItem(
          Icons.location_on_outlined,
          'Location',
          'Yogyakarta, D.I.Y.',
        ),
        _buildProfileItem(Icons.phone_outlined, 'Phone', '+62 812 3456 7890'),
        const Spacer(),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2196F3),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 15.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25.r),
            ),
          ),
          child: Text(
            'Edit Profile',
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2196F3), size: 24.sp),
          SizedBox(width: 15.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
