// lib/services/firebase_service.dart
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class FirebaseService extends GetxService {
  late DatabaseReference _databaseRef;
  late DatabaseReference _nightCoolingRef;

  var isConnected = false.obs;
  var combinedData = <Map<String, dynamic>>[].obs;
  var isLoadingData = false.obs;
  var isInitialized = false.obs;

  // Cache untuk performa
  Map<String, List<Map<String, dynamic>>> _dateCache = {};
  String _lastProcessedHash = '';

  // Raw data untuk reprocessing cepat
  Map<dynamic, dynamic>? _cachedRawData;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeDatabase();
    await _loadInitialData(); // Load data sekali di awal
    _setupDataListener();
  }

  Future<void> _initializeDatabase() async {
    try {
      _databaseRef = FirebaseDatabase.instance.ref();
      _nightCoolingRef = _databaseRef.child('nightCooling');

      _databaseRef.child('.info/connected').onValue.listen((event) {
        isConnected.value = event.snapshot.value == true;
        print(
          'Firebase RTDB ${isConnected.value ? "Connected" : "Disconnected"}',
        );
      });
    } catch (e) {
      print('Error initializing Firebase: $e');
      isConnected.value = false;
    }
  }

  /// Load data awal sekali saja - INI YANG PENTING!
  Future<void> _loadInitialData() async {
    try {
      print('Loading initial data...');
      final snapshot = await _nightCoolingRef.get();

      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        _cachedRawData = data;
        _processCombinedDataOptimized(data);
        isInitialized.value = true;
        print('Initial data loaded: ${combinedData.length} entries');
      } else {
        print('No data found in database');
        isInitialized.value = true;
      }
    } catch (e) {
      print('Error loading initial data: $e');
      isInitialized.value = true;
    }
  }

  void _setupDataListener() {
    _nightCoolingRef.onValue.listen(
      (DatabaseEvent event) {
        if (!isInitialized.value) return; // Skip jika belum init

        if (event.snapshot.exists) {
          final data = event.snapshot.value as Map<dynamic, dynamic>;

          String currentHash = data.hashCode.toString();
          if (currentHash != _lastProcessedHash) {
            _lastProcessedHash = currentHash;
            _cachedRawData = data;
            _processCombinedDataOptimized(data);
            print('Data updated: ${combinedData.length} entries');
          }
        }
      },
      onError: (error) {
        print('Error listening to data changes: $error');
      },
    );
  }

  void _processCombinedDataOptimized(Map<dynamic, dynamic> rawData) {
    try {
      List<Map<String, dynamic>> combined = [];

      Map<dynamic, dynamic>? device1Data = rawData['device1'];
      Map<dynamic, dynamic>? device2Data = rawData['device2'];

      if (device1Data == null || device2Data == null) {
        combinedData.value = [];
        _dateCache.clear();
        return;
      }

      // Build device2 index
      Map<String, Map<dynamic, dynamic>> device2Index = {};
      device2Data.forEach((key, value) {
        if (value is Map && value['timestamp'] != null) {
          device2Index[value['timestamp'].toString()] = value;
        }
      });

      // Process device1
      device1Data.forEach((key1, value1) {
        if (value1 is Map && value1['timestamp'] != null) {
          String timestamp = value1['timestamp'].toString();
          Map<dynamic, dynamic>? device2Match = device2Index[timestamp];

          if (device2Match != null) {
            combined.add(
              _createLightweightDataPoint(timestamp, value1, device2Match),
            );
          }
        }
      });

      // Sort
      combined.sort((a, b) {
        DateTime? dateA = a['dateTime'];
        DateTime? dateB = b['dateTime'];
        if (dateA == null || dateB == null) return 0;
        return dateB.compareTo(dateA);
      });

      combinedData.value = combined;
      _buildDateCache(combined);
    } catch (e) {
      print('Error processing data: $e');
      combinedData.value = [];
    }
  }

  Map<String, dynamic> _createLightweightDataPoint(
    String timestamp,
    Map device1Data,
    Map device2Data,
  ) {
    DateTime? dateTime;
    String date = '';
    String hour = '';

    try {
      dateTime = DateFormat('yyyy-MM-dd HH:mm:ss').parse(timestamp);
      date = DateFormat('yyyy-MM-dd').format(dateTime);
      hour = DateFormat('HH:mm:ss').format(dateTime);
    } catch (e) {
      // Silent fail
    }

    Map? sensor1 = device1Data['sensor1'];
    Map? sensor2 = device1Data['sensor2'];
    Map? dht22 = device2Data['dht22'];

    double s1Temp = sensor1?['temperature']?.toDouble() ?? 0.0;
    double s2Temp = sensor2?['temperature']?.toDouble() ?? 0.0;
    double s1Hum = sensor1?['humidity']?.toDouble() ?? 0.0;
    double s2Hum = sensor2?['humidity']?.toDouble() ?? 0.0;
    double outTemp = dht22?['temperature']?.toDouble() ?? 0.0;
    double outHum = dht22?['humidity']?.toDouble() ?? 0.0;

    double avgTemp = (s1Temp + s2Temp) / 2;

    return {
      'timestamp': timestamp,
      'date': date,
      'hour': hour,
      'dateTime': dateTime,

      // Simplified structure - expand only when needed
      'indoor': {
        'sensor1': {'temperature': s1Temp, 'humidity': s1Hum},
        'sensor2': {'temperature': s2Temp, 'humidity': s2Hum},
        'avgTemperature': avgTemp,
        'avgHumidity': (s1Hum + s2Hum) / 2,
      },
      'outdoor': {'temperature': outTemp, 'humidity': outHum},
      'deltaT': avgTemp - outTemp,
    };
  }

  void _buildDateCache(List<Map<String, dynamic>> data) {
    _dateCache.clear();

    for (var item in data) {
      String date = item['date'] ?? '';
      if (date.isNotEmpty) {
        _dateCache.putIfAbsent(date, () => []).add(item);
      }
    }

    print('Date cache built: ${_dateCache.length} dates');
  }

  /// OPTIMIZED: Get data LANGSUNG dari cache
  Future<List<Map<String, dynamic>>> getSummaryData({
    int? limit,
    bool currentDayOnly = false,
    String? specificDate,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Tunggu sampai initialized
    if (!isInitialized.value) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!isInitialized.value) {
        print('Waiting for initialization...');
        return [];
      }
    }

    try {
      List<Map<String, dynamic>> result;

      // LANGSUNG ambil dari cache - NO ASYNC CALL
      if (currentDayOnly) {
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
        result = List.from(_dateCache[today] ?? []);
      } else if (specificDate != null) {
        result = List.from(_dateCache[specificDate] ?? []);
      } else if (startDate != null && endDate != null) {
        result = [];
        DateTime current = startDate;
        while (current.isBefore(endDate.add(const Duration(days: 1)))) {
          String dateStr = DateFormat('yyyy-MM-dd').format(current);
          result.addAll(_dateCache[dateStr] ?? []);
          current = current.add(const Duration(days: 1));
        }
      } else {
        result = List.from(combinedData);
      }

      if (limit != null && result.length > limit) {
        result = result.take(limit).toList();
      }

      print('Summary data retrieved: ${result.length} entries');
      return result;
    } catch (e) {
      print('Error getting summary data: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getTodayData({int? limit}) async {
    return getSummaryData(currentDayOnly: true, limit: limit);
  }

  Future<List<Map<String, dynamic>>> getDataByDate(
    String date, {
    int? limit,
  }) async {
    return getSummaryData(specificDate: date, limit: limit);
  }

  Future<List<Map<String, dynamic>>> getDataRange({
    required DateTime startDate,
    required DateTime endDate,
    int? limit,
  }) async {
    return getSummaryData(startDate: startDate, endDate: endDate, limit: limit);
  }

  Map<String, dynamic>? getLatestData() {
    return combinedData.isNotEmpty ? combinedData.first : null;
  }

  /// Get data count for specific date - INSTANT
  int getDataCountForDate(String date) {
    return _dateCache[date]?.length ?? 0;
  }

  /// Get available dates - INSTANT
  List<String> getAvailableDates() {
    return _dateCache.keys.toList()..sort((a, b) => b.compareTo(a));
  }

  // ===================================================================
  // METHODS UNTUK TOGGLE WINDOW - BELUM DIGUNAKAN DALAM EKSPERIMEN
  // Karena eksperimen menggunakan jadwal manual (hardcoded):
  // - Tgl 8-9: Jendela buka 04:30-07:00
  // - Tgl 10-11: Jendela tutup 04:30-07:00
  // Methods ini untuk future development ketika kontrol otomatis diaktifkan
  // ===================================================================

  /* FUTURE FEATURE - Tidak digunakan saat ini
  /// Update window angle di device2
  Future<bool> updateWindowAngle(double angle) async {
    try {
      if (!isConnected.value) {
        print('No connection to Firebase');
        return false;
      }

      // Get latest entry key from device2
      final snapshot = await _nightCoolingRef.child('device2').get();

      if (!snapshot.exists) {
        print('No device2 data found');
        return false;
      }

      final device2Data = snapshot.value as Map<dynamic, dynamic>;

      // Get the latest entry key (last key in the map)
      final keys = device2Data.keys.toList();
      if (keys.isEmpty) {
        print('No entries in device2');
        return false;
      }

      final latestKey = keys.last;

      // Update window angle for the latest entry
      await _nightCoolingRef
          .child('device2')
          .child(latestKey.toString())
          .child('window')
          .update({'angle': angle});

      print('Window angle updated to: $angle');
      return true;
    } catch (e) {
      print('Error updating window angle: $e');
      return false;
    }
  }

  /// Toggle window (open = 0.09, close = 0)
  Future<bool> toggleWindow() async {
    final latestData = getLatestData();
    if (latestData == null) {
      print('No latest data available');
      return false;
    }

    final currentAngle = latestData['window']?['angle'] ?? 0.0;
    final newAngle = currentAngle > 0.01
        ? 0.0
        : 0.09; // Toggle between close and open

    return await updateWindowAngle(newAngle);
  }

  /// Open window (set angle to 0.09)
  Future<bool> openWindow() async {
    return await updateWindowAngle(0.09);
  }

  /// Close window (set angle to 0)
  Future<bool> closeWindow() async {
    return await updateWindowAngle(0.0);
  }

  /// Get current window status from latest data
  String getCurrentWindowStatus() {
    final latestData = getLatestData();
    if (latestData == null) return 'unknown';

    return latestData['window']?['status'] ?? 'unknown';
  }

  /// Get current window angle from latest data
  double getCurrentWindowAngle() {
    final latestData = getLatestData();
    if (latestData == null) return 0.0;

    return latestData['window']?['angle'] ?? 0.0;
  }

  /// Check if window is open
  bool get isWindowOpen {
    final angle = getCurrentWindowAngle();
    return angle > 0.01;
  }
  */

  @override
  void onClose() {
    _dateCache.clear();
    _cachedRawData = null;
    super.onClose();
  }
}
