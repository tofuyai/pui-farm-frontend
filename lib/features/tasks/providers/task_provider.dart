import 'package:flutter/foundation.dart';
import '../../../core/network/api_service.dart';
import '../data/task_model.dart';

class TaskProvider extends ChangeNotifier {
  final ApiService _apiService = apiService;

  bool _isLoading = false;
  List<Task> _tasks = [];
  String? _errorMessage;

  // Filter state
  String _statusFilter = 'all';
  String _typeFilter = 'all';
  DateTime _dateFilter = DateTime.now();

  bool get isLoading => _isLoading;
  List<Task> get tasks => _tasks;
  String? get errorMessage => _errorMessage;
  String get statusFilter => _statusFilter;
  String get typeFilter => _typeFilter;
  DateTime get dateFilter => _dateFilter;

  List<Task> get filteredTasks {
    return _tasks.where((task) {
      // Status filter
      if (_statusFilter != 'all') {
        if (_statusFilter == 'pending' && !task.isPending) return false;
        if (_statusFilter == 'accepted' && !task.isAccepted) return false;
        if (_statusFilter == 'completed' && !task.isCompleted) return false;
      }

      // Type filter
      if (_typeFilter != 'all' && task.type.toLowerCase() != _typeFilter) {
        return false;
      }

      // Date filter
      final taskLocal = task.scheduledDatetime.toLocal();
      final taskDate = DateTime(
        taskLocal.year,
        taskLocal.month,
        taskLocal.day,
      );
      final filterDate = DateTime(
        _dateFilter.year,
        _dateFilter.month,
        _dateFilter.day,
      );
      if (taskDate != filterDate) return false;

      return true;
    }).toList();
  }

  int get totalTasksToday {
    return _tasks.where((task) {
      final taskLocal = task.scheduledDatetime.toLocal();
      final taskDate = DateTime(
        taskLocal.year,
        taskLocal.month,
        taskLocal.day,
      );
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      return taskDate == todayDate;
    }).length;
  }

  int get completedTasksToday {
    return filteredTasks.where((task) => task.isCompleted).length;
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setTypeFilter(String type) {
    _typeFilter = type;
    notifyListeners();
  }

  void setDateFilter(DateTime date) {
    _dateFilter = date;
    notifyListeners();
    fetchTasks();
  }

  // Get tasks with optional filters
  Future<void> fetchTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final formattedDate = '${_dateFilter.year}-${_dateFilter.month.toString().padLeft(2, '0')}-${_dateFilter.day.toString().padLeft(2, '0')}';
      final response = await _apiService.get('/tasks', queryParameters: {
        'date': formattedDate,
      });

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        _tasks = data.map((json) => Task.fromJson(json)).toList();
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal memuat tugas';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memuat tugas';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Accept task
  Future<bool> acceptTask(int taskId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.patch('/tasks/$taskId/accept');

      if (response.data['success'] == true) {
        final updatedTask = Task.fromJson(response.data['data']);
        final index = _tasks.indexWhere((t) => t.id == taskId);
        if (index != -1) {
          _tasks[index] = updatedTask;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal menerima tugas';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat menerima tugas';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Mark task as done
  Future<bool> markTaskAsDone(int taskId, {String? notes}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.patch(
        '/tasks/$taskId/done',
        data: notes != null ? {'notes': notes} : null,
      );

      if (response.data['success'] == true) {
        final updatedTask = Task.fromJson(response.data['data']);
        final index = _tasks.indexWhere((t) => t.id == taskId);
        if (index != -1) {
          _tasks[index] = updatedTask;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal menyelesaikan tugas';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat menyelesaikan tugas';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Create new task (Admin only)
  Future<bool> createTask({
    required String title,
    required int cageId,
    required String type,
    required DateTime scheduledDatetime,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post(
        '/tasks',
        data: {
          'title': title,
          'cage_id': cageId,
          'type': type,
          'scheduled_datetime': scheduledDatetime.toIso8601String().split('.').first,
        },
      );

      if (response.data['success'] == true) {
        final newTask = Task.fromJson(response.data['data']);
        _tasks.insert(0, newTask);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal membuat tugas';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat membuat tugas';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Update task (Admin only)
  Future<bool> updateTask({
    required int taskId,
    required String title,
    required int cageId,
    required String type,
    required DateTime scheduledDatetime,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.put(
        '/tasks/$taskId',
        data: {
          'title': title,
          'cage_id': cageId,
          'type': type,
          'scheduled_datetime': scheduledDatetime.toIso8601String().split('.').first,
        },
      );

      if (response.data['success'] == true) {
        final updatedTask = Task.fromJson(response.data['data']);
        final index = _tasks.indexWhere((t) => t.id == taskId);
        if (index != -1) {
          _tasks[index] = updatedTask;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal memperbarui tugas';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memperbarui tugas';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Delete task (Admin only)
  Future<bool> deleteTask(int taskId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.delete('/tasks/$taskId');

      if (response.data['success'] == true) {
        _tasks.removeWhere((t) => t.id == taskId);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal menghapus tugas';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat menghapus tugas';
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