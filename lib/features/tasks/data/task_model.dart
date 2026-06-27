import 'package:equatable/equatable.dart';

class Task extends Equatable {
  final int id;
  final String title;
  final String type;
  final String status;
  final DateTime scheduledDatetime;
  final Cage? cage;
  final String? acceptedBy;
  final DateTime? acceptedAt;
  final String? completedBy;
  final DateTime? completedAt;
  final DateTime? createdAt;
  final String? completionNotes;

  const Task({
    required this.id,
    required this.title,
    required this.type,
    required this.status,
    required this.scheduledDatetime,
    this.cage,
    this.acceptedBy,
    this.acceptedAt,
    this.completedBy,
    this.completedAt,
    this.createdAt,
    this.completionNotes,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      title: json['title'] as String,
      type: json['type'] as String,
      status: json['status'] as String,
      scheduledDatetime: DateTime.parse(json['scheduled_datetime'] as String),
      cage: json['cage'] != null ? Cage.fromJson(json['cage']) : null,
      acceptedBy: json['accepted_by'] as String?,
      acceptedAt: json['accepted_at'] != null
          ? DateTime.parse(json['accepted_at'] as String)
          : null,
      completedBy: json['completed_by'] != null 
          ? (json['completed_by'] is Map ? json['completed_by']['name'] as String : json['completed_by'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      completionNotes: json['completion_notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'status': status,
      'scheduled_datetime': scheduledDatetime.toIso8601String(),
      'cage': cage?.toJson(),
      'accepted_by': acceptedBy,
      'accepted_at': acceptedAt?.toIso8601String(),
      'completed_by': completedBy,
      'completed_at': completedAt?.toIso8601String(),
      'completion_notes': completionNotes,
    };
  }

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isAccepted => status.toLowerCase() == 'diterima' || status.toLowerCase() == 'accepted';
  bool get isCompleted => status.toLowerCase() == 'selesai' || status.toLowerCase() == 'completed';
  bool get isCancelled => status.toLowerCase() == 'dibatalkan' || status.toLowerCase() == 'cancelled';

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'diterima':
      case 'accepted':
        return 'Diterima';
      case 'selesai':
      case 'completed':
        return 'Selesai';
      case 'dibatalkan':
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  String get typeLabel {
    switch (type.toLowerCase()) {
      case 'pakan':
        return 'Pakan';
      case 'kebersihan':
        return 'Kebersihan';
      case 'kesehatan':
        return 'Kesehatan';
      case 'vaksin':
        return 'Vaksin';
      default:
        return type;
    }
  }

  String get typeIcon {
    switch (type.toLowerCase()) {
      case 'pakan':
        return '🍽️';
      case 'kebersihan':
        return '🧹';
      case 'kesehatan':
        return '💊';
      case 'vaksin':
        return '💉';
      default:
        return '📋';
    }
  }

  @override
  List<Object?> get props => [
        id,
        title,
        type,
        status,
        scheduledDatetime,
        cage,
        acceptedBy,
        acceptedAt,
        completedBy,
        completedAt,
        completionNotes,
      ];
}

class Cage extends Equatable {
  final int id;
  final String name;

  const Cage({required this.id, required this.name});

  factory Cage.fromJson(Map<String, dynamic> json) {
    return Cage(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  List<Object?> get props => [id, name];
}