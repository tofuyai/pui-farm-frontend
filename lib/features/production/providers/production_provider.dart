import 'package:flutter/material.dart';
import '../../../core/network/api_service.dart';
import '../../../core/constants/api_endpoints.dart';
import '../data/production_record_model.dart';

class ProductionProvider extends ChangeNotifier {
  final ApiService _apiService = apiService;

  bool _isLoading = false;
  List<ProductionRecord> _records = [];
  String? _errorMessage;

  // Cages list loading
  List<Map<String, dynamic>> _cages = [];
  bool _isCagesLoading = false;

  bool get isLoading => _isLoading;
  List<ProductionRecord> get records => _records;
  String? get errorMessage => _errorMessage;

  List<Map<String, dynamic>> get cages => _cages;
  bool get isCagesLoading => _isCagesLoading;

  // Get all production records
  Future<void> fetchRecords() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiEndpoints.productionRecords);

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        _records = data.map((json) => ProductionRecord.fromJson(json)).toList();
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal memuat data produksi';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memuat data produksi';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch cages dynamically
  Future<void> fetchCages() async {
    _isCagesLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get('/cages');

      if (response.data['success'] == true) {
        _cages = List<Map<String, dynamic>>.from(response.data['data']);
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal memuat data kandang';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memuat data kandang';
    }

    _isCagesLoading = false;
    notifyListeners();
  }

  // Add new production record
  Future<bool> addRecord({
    required int cageId,
    required DateTime date,
    required int eggCount,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post(
        ApiEndpoints.productionRecords,
        data: {
          'cage_id': cageId,
          'date': date.toIso8601String().split('T')[0],
          'egg_count': eggCount,
          'notes': notes,
        },
      );

      if (response.data['success'] == true) {
        final newRecord = ProductionRecord.fromJson(response.data['data']);
        _records.insert(0, newRecord);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal menyimpan data produksi';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat menyimpan data produksi';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Update production record
  Future<bool> updateRecord({
    required int id,
    required int cageId,
    required DateTime date,
    required int eggCount,
    String? notes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.put(
        '${ApiEndpoints.productionRecords}/$id',
        data: {
          'cage_id': cageId,
          'date': date.toIso8601String().split('T')[0],
          'egg_count': eggCount,
          'notes': notes,
        },
      );

      if (response.data['success'] == true) {
        final updatedRecord = ProductionRecord.fromJson(response.data['data']);
        final index = _records.indexWhere((r) => r.id == id);
        if (index != -1) {
          _records[index] = updatedRecord;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal memperbarui data produksi';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memperbarui data produksi';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Delete production record
  Future<bool> deleteRecord(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('${ApiEndpoints.productionRecords}/$id');

      if (response.data['success'] == true) {
        _records.removeWhere((r) => r.id == id);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal menghapus data produksi';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat menghapus data produksi';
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