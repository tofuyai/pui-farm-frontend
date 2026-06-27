import 'package:flutter/material.dart';
import '../../../core/network/api_service.dart';
import '../../../core/constants/api_endpoints.dart';
import '../data/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final ApiService _apiService = apiService;

  bool _isLoading = false;
  List<NotificationItem> _notifications = [];
  String? _errorMessage;

  bool get isLoading => _isLoading;
  List<NotificationItem> get notifications => _notifications;
  List<NotificationItem> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();
  int get unreadCount => unreadNotifications.length;
  String? get errorMessage => _errorMessage;

  // Fetch all notifications
  Future<void> fetchNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiEndpoints.notifications);

      if (response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        _notifications = data.map((json) => NotificationItem.fromJson(json)).toList();
      } else {
        _errorMessage = response.data['message'] ?? 'Gagal memuat notifikasi';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memuat notifikasi';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      final response = await _apiService.patch(
        '${ApiEndpoints.notifications}/$notificationId/read',
      );

      if (response.data['success'] == true) {
        final index = _notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          // Create a new instance with read_at set
          final notification = _notifications[index];
          _notifications[index] = NotificationItem(
            id: notification.id,
            title: notification.title,
            message: notification.message,
            createdAt: notification.createdAt,
            readAt: DateTime.now(),
          );
          notifyListeners();
        }
        return true;
      }
    } catch (e) {
      debugPrint('Failed to mark notification as read: $e');
    }
    return false;
  }

  // Add local notification (for testing or demo)
  void addLocalNotification({
    required String title,
    required String message,
  }) {
    final notification = NotificationItem(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      message: message,
      createdAt: DateTime.now(),
    );
    _notifications.insert(0, notification);
    notifyListeners();
  }

  // Delete notification
  Future<bool> deleteNotification(String notificationId) async {
    try {
      final response = await _apiService.delete(
        '${ApiEndpoints.notifications}/$notificationId',
      );

      if (response.data['success'] == true) {
        _notifications.removeWhere((n) => n.id == notificationId);
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Failed to delete notification: $e');
    }
    return false;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}