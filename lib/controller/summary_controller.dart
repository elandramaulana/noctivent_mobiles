// lib/controllers/summary_controller.dart
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:noctivent_mobile/services/firebase_service.dart';
import 'dart:async';

class SummaryController extends GetxController {
  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  var summaryData = <Map<String, dynamic>>[].obs;
  var filteredData = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var selectedDate = ''.obs;
  var searchQuery = ''.obs;

  var filterMode = FilterMode.today.obs;

  var currentPage = 0.obs;
  var itemsPerPage = 20; // Increased from 10
  var totalPages = 0.obs;

  var windowStatusFilter = WindowStatusFilter.all.obs;
  var sortDescending = true.obs;

  Timer? _filterDebounce;
  StreamSubscription? _dataSubscription;

  @override
  void onInit() {
    super.onInit();
    print('[SummaryController] Initializing...');
    _initializeData();
    _setupListeners();
  }

  void _initializeData() {
    // Ubah default filter mode sesuai kebutuhan:
    // - FilterMode.today = tampilkan hari ini saja (FAST, recommended)
    // - FilterMode.all = tampilkan semua data (SLOWER, tapi complete)

    filterMode.value =
        FilterMode.all; // <-- Ganti ke .today jika ingin hari ini saja
    selectedDate.value = DateFormat('yyyy-MM-dd').format(DateTime.now());

    // Tunggu Firebase service initialized
    if (_firebaseService.isInitialized.value) {
      _loadDataImmediate();
    } else {
      // Wait for initialization
      ever(_firebaseService.isInitialized, (bool initialized) {
        if (initialized) {
          _loadDataImmediate();
        }
      });
    }
  }

  /// Load data IMMEDIATELY dari cache yang sudah ada
  void _loadDataImmediate() {
    print('[SummaryController] Loading data immediately from cache');

    // Ambil data langsung dari kombinasi data yang sudah ada
    switch (filterMode.value) {
      case FilterMode.today:
        _loadTodayDataSync();
        break;
      case FilterMode.all:
        _loadAllDataSync();
        break;
      case FilterMode.custom:
        if (selectedDate.value.isNotEmpty) {
          _loadDateDataSync(selectedDate.value);
        }
        break;
    }
  }

  void _setupListeners() {
    // Listen langsung ke combinedData - ini sudah real-time
    _dataSubscription = _firebaseService.combinedData.listen((data) {
      print('[SummaryController] Data update received: ${data.length} entries');
      _loadDataImmediate(); // Reload dari cache
    });

    // Debounced filters
    ever(windowStatusFilter, (_) => _debouncedApplyFilters());
    ever(searchQuery, (_) => _debouncedApplyFilters());
    ever(sortDescending, (_) => _debouncedApplyFilters());
    ever(filterMode, (_) => _handleFilterModeChange());
  }

  void _debouncedApplyFilters() {
    _filterDebounce?.cancel();
    _filterDebounce = Timer(const Duration(milliseconds: 200), () {
      _applyFilters();
    });
  }

  void _handleFilterModeChange() {
    print('[SummaryController] Filter mode changed to: ${filterMode.value}');
    _loadDataImmediate();
  }

  /// SYNCHRONOUS load from cache - NO AWAIT
  void _loadTodayDataSync() {
    filterMode.value = FilterMode.today;
    selectedDate.value = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final today = selectedDate.value;
    final todayData = _firebaseService.combinedData
        .where((item) => item['date'] == today)
        .toList();

    summaryData.value = todayData;
    _applyFilters();
    print('[SummaryController] Today data loaded: ${todayData.length} entries');
  }

  void _loadAllDataSync() {
    filterMode.value = FilterMode.all;
    selectedDate.value = '';

    summaryData.value = List.from(_firebaseService.combinedData);
    _applyFilters();
    print('[SummaryController] All data loaded: ${summaryData.length} entries');
  }

  void _loadDateDataSync(String date) {
    filterMode.value = FilterMode.custom;
    selectedDate.value = date;

    final dateData = _firebaseService.combinedData
        .where((item) => item['date'] == date)
        .toList();

    summaryData.value = dateData;
    _applyFilters();
    print('[SummaryController] Date data loaded: ${dateData.length} entries');
  }

  /// Public methods - menggunakan sync loading
  Future<void> loadTodayData({int? limit}) async {
    _loadTodayDataSync();
  }

  Future<void> loadAllData({int? limit}) async {
    _loadAllDataSync();
  }

  Future<void> loadDataByDate(DateTime date, {int? limit}) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    _loadDateDataSync(dateStr);
  }

  Future<void> refreshData() async {
    print('[SummaryController] Refreshing data');
    _loadDataImmediate();
  }

  void _applyFilters() {
    List<Map<String, dynamic>> filtered = summaryData;

    // Window status filter
    if (windowStatusFilter.value != WindowStatusFilter.all) {
      filtered = filtered.where((data) {
        String status = data['window']?['status'] ?? 'close';
        switch (windowStatusFilter.value) {
          case WindowStatusFilter.open:
            return status == 'open';
          case WindowStatusFilter.close:
            return status == 'close';
          case WindowStatusFilter.partial:
            return status == 'partial';
          default:
            return true;
        }
      }).toList();
    }

    // Search filter
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      filtered = filtered.where((data) {
        return data['date'].toString().toLowerCase().contains(query) ||
            data['hour'].toString().toLowerCase().contains(query) ||
            (data['window']?['status']?.toString().toLowerCase() ?? '')
                .contains(query);
      }).toList();
    }

    // Sort
    if (filtered.length > 1) {
      filtered.sort((a, b) {
        DateTime? dateA = a['dateTime'];
        DateTime? dateB = b['dateTime'];
        if (dateA == null || dateB == null) return 0;
        return sortDescending.value
            ? dateB.compareTo(dateA)
            : dateA.compareTo(dateB);
      });
    }

    filteredData.value = filtered;
    _calculatePagination();
    print('[SummaryController] Filters applied: ${filtered.length} entries');
  }

  void _calculatePagination() {
    totalPages.value = (filteredData.length / itemsPerPage).ceil();
    if (currentPage.value >= totalPages.value && totalPages.value > 0) {
      currentPage.value = totalPages.value - 1;
    }
  }

  List<Map<String, dynamic>> getPaginatedData() {
    final startIndex = currentPage.value * itemsPerPage;
    final endIndex = (startIndex + itemsPerPage).clamp(0, filteredData.length);

    if (startIndex >= filteredData.length) return [];
    return filteredData.sublist(startIndex, endIndex);
  }

  void nextPage() {
    if (currentPage.value < totalPages.value - 1) {
      currentPage.value++;
    }
  }

  void previousPage() {
    if (currentPage.value > 0) {
      currentPage.value--;
    }
  }

  void goToPage(int page) {
    if (page >= 0 && page < totalPages.value) {
      currentPage.value = page;
    }
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    currentPage.value = 0;
  }

  void setDateFilter(String date) {
    if (date.isEmpty) {
      _loadAllDataSync();
    } else {
      try {
        _loadDateDataSync(date);
      } catch (e) {
        print('Invalid date format: $date');
      }
    }
    currentPage.value = 0;
  }

  void clearFilters() {
    searchQuery.value = '';
    windowStatusFilter.value = WindowStatusFilter.all;
    currentPage.value = 0;
    _loadTodayDataSync();
  }

  void setWindowStatusFilter(WindowStatusFilter status) {
    windowStatusFilter.value = status;
    currentPage.value = 0;
  }

  void toggleSortOrder() {
    sortDescending.value = !sortDescending.value;
  }

  Map<String, dynamic> getStatistics() {
    if (filteredData.isEmpty) {
      return {
        'totalEntries': 0,
        'openCount': 0,
        'closeCount': 0,
        'partialCount': 0,
        'avgIndoorTemp': 0.0,
        'avgIndoorHumidity': 0.0,
        'avgOutdoorTemp': 0.0,
        'avgOutdoorHumidity': 0.0,
        'avgWindowAngle': 0.0,
      };
    }

    int openCount = 0, closeCount = 0, partialCount = 0;
    double sumIT = 0, sumIH = 0, sumOT = 0, sumOH = 0, sumWA = 0;

    for (var data in filteredData) {
      String status = data['window']?['status'] ?? 'close';
      if (status == 'open')
        openCount++;
      else if (status == 'close')
        closeCount++;
      else if (status == 'partial')
        partialCount++;

      sumIT += (data['indoor']?['avgTemperature'] ?? 0.0) as double;
      sumIH += (data['indoor']?['avgHumidity'] ?? 0.0) as double;
      sumOT += (data['outdoor']?['temperature'] ?? 0.0) as double;
      sumOH += (data['outdoor']?['humidity'] ?? 0.0) as double;
      sumWA += (data['window']?['angle'] ?? 0.0) as double;
    }

    int count = filteredData.length;
    return {
      'totalEntries': count,
      'openCount': openCount,
      'closeCount': closeCount,
      'partialCount': partialCount,
      'avgIndoorTemp': sumIT / count,
      'avgIndoorHumidity': sumIH / count,
      'avgOutdoorTemp': sumOT / count,
      'avgOutdoorHumidity': sumOH / count,
      'avgWindowAngle': sumWA / count,
    };
  }

  Map<String, dynamic>? getLatestData() {
    return summaryData.isNotEmpty ? summaryData.first : null;
  }

  String formatLastUpdate() {
    final latest = getLatestData();
    if (latest == null || latest['timestamp'] == null) {
      return 'No data';
    }

    try {
      final dateTime = DateFormat(
        'yyyy-MM-dd HH:mm:ss',
      ).parse(latest['timestamp']);
      return DateFormat('dd/MM/yyyy HH:mm:ss').format(dateTime);
    } catch (e) {
      return latest['timestamp'].toString();
    }
  }

  String getFilterInfo() {
    switch (filterMode.value) {
      case FilterMode.today:
        return 'Today (${DateFormat('dd/MM/yyyy').format(DateTime.now())})';
      case FilterMode.all:
        return 'All Data';
      case FilterMode.custom:
        if (selectedDate.value.isNotEmpty) {
          try {
            final date = DateFormat('yyyy-MM-dd').parse(selectedDate.value);
            return DateFormat('dd/MM/yyyy').format(date);
          } catch (e) {
            return selectedDate.value;
          }
        }
        return 'Custom Date';
    }
  }

  @override
  void onClose() {
    print('[SummaryController] Disposing...');
    _filterDebounce?.cancel();
    _dataSubscription?.cancel();
    super.onClose();
  }
}

enum FilterMode { today, all, custom }

enum WindowStatusFilter { all, open, close, partial }
