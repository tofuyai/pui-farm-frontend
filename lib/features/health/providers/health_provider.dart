import 'package:flutter/foundation.dart';
import '../../../core/network/api_service.dart';
import '../data/health_record_model.dart';

class HealthProvider extends ChangeNotifier {
  final ApiService _apiService = apiService;

  bool _isLoading = false;
  List<HealthRecord> _records = [];
  String? _errorMessage;

  // Cages & Birds form options
  List<Map<String, dynamic>> _birds = [];
  List<Map<String, dynamic>> _cages = [];
  bool _isOptionsLoading = false;

  bool get isLoading => _isLoading;
  List<HealthRecord> get records => _records;
  String? get errorMessage => _errorMessage;

  List<Map<String, dynamic>> get birds => _birds;
  List<Map<String, dynamic>> get cages => _cages;
  bool get isOptionsLoading => _isOptionsLoading;

  // Get all health records
  Future<void> fetchRecords() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/health-reports');

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        _records = data.map((json) => HealthRecord.fromJson(json)).toList();
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal memuat data kesehatan';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memuat data kesehatan';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch form options (active birds and cages)
  Future<void> fetchFormOptions() async {
    _isOptionsLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final birdsResp = await _apiService.get('/birds');
      final cagesResp = await _apiService.get('/cages');

      if (birdsResp.data['success'] == true && cagesResp.data['success'] == true) {
        _birds = List<Map<String, dynamic>>.from(birdsResp.data['data']);
        _cages = List<Map<String, dynamic>>.from(cagesResp.data['data']);
      } else {
        _errorMessage = 'Gagal memuat pilihan burung dan kandang';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memuat pilihan form';
    }

    _isOptionsLoading = false;
    notifyListeners();
  }

  // Add new health record
  Future<bool> addRecord({
    required int birdId,
    required int cageId,
    required String condition,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post(
        '/health-reports',
        data: {
          'bird_id': birdId,
          'cage_id': cageId,
          'condition': condition,
          'notes': notes,
        },
      );

      if (response.data['success'] == true) {
        final newRecord = HealthRecord.fromJson(response.data['data']);
        _records.insert(0, newRecord);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal menyimpan laporan kesehatan';
      }
    } catch (e, stack) {
      debugPrint('Error adding record: $e');
      debugPrint('Stacktrace: $stack');
      _errorMessage = 'Terjadi kesalahan: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Update an existing health record
  Future<bool> updateRecord({
    required int id,
    required int birdId,
    required int cageId,
    required String condition,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.put(
        '/health-reports/$id',
        data: {
          'bird_id': birdId,
          'cage_id': cageId,
          'condition': condition,
          'notes': notes,
        },
      );

      if (response.data['success'] == true) {
        final updatedRecord = HealthRecord.fromJson(response.data['data']);
        final index = _records.indexWhere((r) => r.id == id);
        if (index != -1) {
          _records[index] = updatedRecord;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal memperbarui laporan kesehatan';
      }
    } catch (e, stack) {
      debugPrint('Error updating record: $e');
      debugPrint('Stacktrace: $stack');
      _errorMessage = 'Terjadi kesalahan: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Delete a health record
  Future<bool> deleteRecord(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('/health-reports/$id');

      if (response.data['success'] == true) {
        _records.removeWhere((r) => r.id == id);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal menghapus laporan kesehatan';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat menghapus laporan kesehatan';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}