import 'package:equatable/equatable.dart';

class NotificationItem extends Equatable {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final DateTime? readAt;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.readAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final isRead = json['is_read'] == true || json['is_read'] == 1 || json['is_read'] == '1';
    return NotificationItem(
      id: json['id'].toString(),
      title: json['title'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      readAt: isRead ? DateTime.now() : null,
    );
  }

  bool get isRead => readAt != null;

  @override
  List<Object?> get props => [id, title, message, createdAt, readAt];
}