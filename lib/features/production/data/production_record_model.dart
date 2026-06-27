import 'package:equatable/equatable.dart';

class ProductionRecord extends Equatable {
  final int id;
  final int cageId;
  final String cageName;
  final DateTime date;
  final int eggCount;
  final String? recordedBy;
  final String? notes;
  final DateTime? createdAt;

  const ProductionRecord({
    required this.id,
    required this.cageId,
    required this.cageName,
    required this.date,
    required this.eggCount,
    this.recordedBy,
    this.notes,
    this.createdAt,
  });

  factory ProductionRecord.fromJson(Map<String, dynamic> json) {
    return ProductionRecord(
      id: json['id'] as int,
      cageId: json['cage_id'] as int? ?? 0,
      cageName: json['cage_name'] as String? ?? json['cage']?['name'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      eggCount: json['egg_count'] as int,
      recordedBy: json['recorded_by'] as String?,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cage_id': cageId,
      'cage_name': cageName,
      'date': date.toIso8601String().split('T')[0],
      'egg_count': eggCount,
      'recorded_by': recordedBy,
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [id, cageId, cageName, date, eggCount, recordedBy, notes];
}