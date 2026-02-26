// lib/controllers/home_controller.dart
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:noctivent_mobile/services/firebase_service.dart';
import 'dart:async';

class HomeController extends GetxController {
  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  // Observable variables for UI
  RxBool isFirebaseConnected = false.obs;
  var isLoadingEnergySaving = false.obs;
  var isLoadingRCD = false.obs;

  // Sensor data
  var temperature = 0.0.obs;
  var humidity = 0.0.obs;

  // Location
  var location = 'Indoor'.obs;
  var subLocation = 'Living Room'.obs;

  // Date and time
  var currentDate = ''.obs;
  var currentTime = ''.obs;
  var lastUpdate = ''.obs;

  // Energy saving calculation
  var energySaving = 0.0.obs;
  var windowOpenDuration = 0.0.obs; // dalam jam

  // Reduced Cooling Demand (RCD) calculation
  var reducedCoolingDemand = 0.0.obs;
  var deltaTOpen = 0.0.obs;
  var deltaTClosed = 0.0.obs;

  // AC time - 14 jam seperti yang diminta
  final double totalACHours = 14.0;

  // Timer for clock
  Timer? _clockTimer;

  // Flag untuk mencegah multiple calculation
  var _isCalculatingStats = false;

  @override
  void onInit() {
    super.onInit();
    _setupListeners();
    _startClock();
    _loadInitialData();
  }

  /// Setup listeners untuk perubahan data real-time
  void _setupListeners() {
    // Listen to connection status
    ever(_firebaseService.isConnected, (bool connected) {
      isFirebaseConnected.value = connected;
      update(); // Update GetBuilder
    });

    // Listen to data changes
    ever(_firebaseService.combinedData, (List<Map<String, dynamic>> data) {
      if (data.isNotEmpty) {
        _updateLatestData(data.first);
        update(); // Update GetBuilder
      }
    });
  }

  /// Start clock timer
  void _startClock() {
    _updateDateTime();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateDateTime();
    });
  }

  /// Update current date and time
  void _updateDateTime() {
    final now = DateTime.now();
    currentDate.value = DateFormat('EEEE, dd MMM yyyy').format(now);
    currentTime.value = DateFormat('HH:mm:ss').format(now);
  }

  /// Load initial data
  Future<void> _loadInitialData() async {
    try {
      // Get latest data
      final latestData = _firebaseService.getLatestData();
      if (latestData != null) {
        _updateLatestData(latestData);
      }

      // Calculate energy saving dan RCD stats
      await calculateEnergySavingStats();
      await calculateReducedCoolingDemand();
    } catch (e) {
      print('Error loading initial data: $e');
    }
  }

  /// Update latest sensor readings
  void _updateLatestData(Map<String, dynamic> data) {
    try {
      // Use indoor average temperature and humidity
      temperature.value = data['indoor']?['avgTemperature']?.toDouble() ?? 0.0;
      humidity.value = data['indoor']?['avgHumidity']?.toDouble() ?? 0.0;

      // Last update timestamp
      if (data['timestamp'] != null) {
        lastUpdate.value = data['timestamp'];
      }

      update(); // Update GetBuilder
    } catch (e) {
      print('Error updating latest data: $e');
    }
  }

  /// Tentukan apakah jendela buka berdasarkan tanggal eksperimen
  /// Eksperimen: 8-9 Okt = buka, 10-11 Okt = tutup
  bool _isWindowOpenOnDate(DateTime date) {
    int day = date.day;
    // Hardcode sesuai skenario eksperimen
    return day == 8 || day == 9;
  }

  /// Calculate energy saving statistics
  /// Formula: Energy Saving = (y / 14) × 100%
  /// y = durasi jendela buka di jam 04:30 - 07:00
  Future<void> calculateEnergySavingStats() async {
    if (_isCalculatingStats) {
      return;
    }

    try {
      _isCalculatingStats = true;
      isLoadingEnergySaving.value = true;

      // Get today's data
      final todayData = await _firebaseService.getTodayData();

      if (todayData.isEmpty) {
        _resetEnergySavingStats();
        return;
      }

      // Cek apakah hari ini jendela buka
      DateTime today = DateTime.now();
      bool isWindowOpen = _isWindowOpenOnDate(today);

      if (isWindowOpen) {
        // Jika jendela buka, durasi = 2.5 jam (04:30 - 07:00)
        windowOpenDuration.value = 2.5;
      } else {
        // Jika jendela tutup, durasi = 0 jam
        windowOpenDuration.value = 0.0;
      }

      // Hitung energy saving percentage
      energySaving.value = (windowOpenDuration.value / totalACHours) * 100;

      print('Energy Saving Calculated:');
      print('- Window Open Duration: ${windowOpenDuration.value} hours');
      print('- Energy Saving: ${energySaving.value.toStringAsFixed(2)}%');

      update(); // Update GetBuilder
    } catch (e) {
      print('Error calculating energy saving stats: $e');
      _resetEnergySavingStats();
    } finally {
      _isCalculatingStats = false;
      isLoadingEnergySaving.value = false;
    }
  }

  /// Calculate Reduced Cooling Demand (RCD)
  /// Formula:
  /// 1. Tin,avg = (Tin,atas + Tin,bawah) / 2
  /// 2. ΔT = Tin,avg - Tout
  /// 3. Z = ΔT_closed - ΔT_open
  /// 4. RCD (%) = (Z / ΔT_closed) × 100%
  ///
  /// Data yang digunakan: jam 12:00 siang (titik terpanas)
  /// - Hari 8-9: rata-rata ΔT_open
  /// - Hari 10-11: rata-rata ΔT_closed
  Future<void> calculateReducedCoolingDemand() async {
    try {
      isLoadingRCD.value = true;

      // Ambil data dari tanggal 8-11 Oktober 2025
      DateTime startDate = DateTime(2025, 10, 8);
      DateTime endDate = DateTime(2025, 10, 11, 23, 59, 59);

      final experimentData = await _firebaseService.getDataRange(
        startDate: startDate,
        endDate: endDate,
      );

      if (experimentData.isEmpty) {
        _resetRCDStats();
        return;
      }

      // Filter data jam 12:00 untuk setiap hari
      Map<int, double> deltaTByDay = {};

      for (var data in experimentData) {
        DateTime? dateTime = data['dateTime'];
        if (dateTime == null) continue;

        int day = dateTime.day;
        int hour = dateTime.hour;

        // Ambil data jam 12:00, jika tidak ada ambil jam terdekat setelahnya (12:01, 12:02, dst)
        if (hour == 12 && !deltaTByDay.containsKey(day)) {
          double deltaT = data['deltaT']?.toDouble() ?? 0.0;
          deltaTByDay[day] = deltaT;
          print(
            'Day $day at ${dateTime.hour}:${dateTime.minute} - ΔT: $deltaT',
          );
        }
      }

      // Hitung rata-rata ΔT untuk hari open (8-9) dan closed (10-11)
      List<double> deltaTOpenList = [];
      List<double> deltaTClosedList = [];

      deltaTByDay.forEach((day, deltaT) {
        if (day == 8 || day == 9) {
          deltaTOpenList.add(deltaT);
        } else if (day == 10 || day == 11) {
          deltaTClosedList.add(deltaT);
        }
      });

      // Validasi: pastikan ada data untuk kedua kondisi
      if (deltaTOpenList.isEmpty || deltaTClosedList.isEmpty) {
        print('RCD Calculation: Insufficient data');
        _resetRCDStats();
        return;
      }

      // Hitung rata-rata
      double avgDeltaTOpen =
          deltaTOpenList.reduce((a, b) => a + b) / deltaTOpenList.length;
      double avgDeltaTClosed =
          deltaTClosedList.reduce((a, b) => a + b) / deltaTClosedList.length;

      deltaTOpen.value = avgDeltaTOpen;
      deltaTClosed.value = avgDeltaTClosed;

      // Hitung Z dan RCD
      double z = avgDeltaTClosed - avgDeltaTOpen;
      double rcd = 0.0;

      if (avgDeltaTClosed > 0) {
        rcd = (z / avgDeltaTClosed) * 100;
      }

      reducedCoolingDemand.value = rcd;

      print('RCD Calculated:');
      print('- ΔT Open (avg 8-9): ${avgDeltaTOpen.toStringAsFixed(2)}°C');
      print('- ΔT Closed (avg 10-11): ${avgDeltaTClosed.toStringAsFixed(2)}°C');
      print('- Z: ${z.toStringAsFixed(2)}°C');
      print('- RCD: ${rcd.toStringAsFixed(2)}%');

      update();
    } catch (e) {
      print('Error calculating RCD: $e');
      _resetRCDStats();
    } finally {
      isLoadingRCD.value = false;
    }
  }

  /// Reset energy saving stats to zero
  void _resetEnergySavingStats() {
    windowOpenDuration.value = 0.0;
    energySaving.value = 0.0;
    update();
  }

  /// Reset RCD stats to zero
  void _resetRCDStats() {
    deltaTOpen.value = 0.0;
    deltaTClosed.value = 0.0;
    reducedCoolingDemand.value = 0.0;
    update();
  }

  // ===================================================================
  // TOGGLE VENTILATION - BELUM DIGUNAKAN DALAM EKSPERIMEN
  // Method ini untuk future development ketika kontrol manual diaktifkan
  // Saat ini sistem menggunakan jadwal hardcoded berdasarkan tanggal
  // ===================================================================

  /* FUTURE FEATURE - Tidak digunakan saat ini
  /// Toggle window ventilation
  Future<void> toggleVentilation() async {
    if (isToggling.value) {
      return;
    }

    try {
      isToggling.value = true;
      update();

      final currentAngle = windowAngle.value;
      bool success;

      if (currentAngle > 0.01) {
        // Currently open -> Close it
        success = await _firebaseService.closeWindow();
        if (success) {
          Get.snackbar(
            'Success',
            'Window closed',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
          );
        }
      } else {
        // Currently closed -> Open it
        success = await _firebaseService.openWindow();
        if (success) {
          Get.snackbar(
            'Success',
            'Window opened',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
          );
        }
      }

      if (!success) {
        Get.snackbar(
          'Error',
          'Failed to toggle window',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      print('Error toggling window: $e');
      Get.snackbar(
        'Error',
        'Failed to toggle window: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isToggling.value = false;
      update();
    }
  }
  */

  /// Get formatted last update time
  String getFormattedLastUpdate() {
    if (lastUpdate.value.isEmpty) {
      return 'No data';
    }

    try {
      final dateTime = DateFormat(
        'yyyy-MM-dd HH:mm:ss',
      ).parse(lastUpdate.value);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inSeconds < 60) {
        return '${difference.inSeconds}s ago';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else {
        return DateFormat('dd/MM HH:mm').format(dateTime);
      }
    } catch (e) {
      return lastUpdate.value;
    }
  }

  /// Check if it's day time (6 AM - 6 PM)
  bool get isDayTime {
    final now = DateTime.now();
    final hour = now.hour;
    return hour >= 6 && hour < 18;
  }

  /// Refresh all data
  Future<void> refreshData() async {
    try {
      final latestData = _firebaseService.getLatestData();
      if (latestData != null) {
        _updateLatestData(latestData);
      }

      await calculateEnergySavingStats();
      await calculateReducedCoolingDemand();

      Get.snackbar(
        'Success',
        'Data refreshed',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
      );
    } catch (e) {
      print('Error refreshing data: $e');
      Get.snackbar(
        'Error',
        'Failed to refresh data',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    _clockTimer?.cancel();
    super.onClose();
  }
}
