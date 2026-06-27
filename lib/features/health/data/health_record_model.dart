import 'package:equatable/equatable.dart';

class HealthRecord extends Equatable {
  final int id;
  final int birdId;
  final String birdCode;
  final int cageId;
  final String cageName;
  final String condition; // sakit, cedera, mati
  final String status; // pending, proses, selesai
  final String? notes;
  final String? reporterName;
  final DateTime? createdAt;

  const HealthRecord({
    required this.id,
    required this.birdId,
    required this.birdCode,
    required this.cageId,
    required this.cageName,
    required this.condition,
    required this.status,
    this.notes,
    this.reporterName,
    this.createdAt,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    final birdJson = json['bird'] as Map<String, dynamic>? ?? {};
    final cageJson = json['cage'] as Map<String, dynamic>? ?? {};
    final reporterJson = json['reporter'] as Map<String, dynamic>? ?? {};

    return HealthRecord(
      id: json['id'] as int,
      birdId: birdJson['id'] as int? ?? json['bird_id'] as int? ?? 0,
      birdCode: birdJson['code'] as String? ?? '',
      cageId: cageJson['id'] as int? ?? json['cage_id'] as int? ?? 0,
      cageName: cageJson['name'] as String? ?? '',
      condition: json['condition'] as String? ?? 'sakit',
      status: json['status'] as String? ?? 'pending',
      notes: json['notes'] as String?,
      reporterName: reporterJson['name'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bird_id': birdId,
      'cage_id': cageId,
      'condition': condition,
      'status': status,
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [
        id,
        birdId,
        birdCode,
        cageId,
        cageName,
        condition,
        status,
        notes,
        reporterName,
        createdAt,
      ];
}