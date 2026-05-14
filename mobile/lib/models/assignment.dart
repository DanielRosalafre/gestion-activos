import 'asset.dart';
import 'employee.dart';

class Assignment {
  const Assignment({
    this.id,
    required this.asset,
    required this.employee,
    this.assignedAt,
    this.returnedAt,
    this.notes,
  });

  final int? id;
  final Asset asset;
  final Employee employee;
  final String? assignedAt;
  final String? returnedAt;
  final String? notes;

  bool get isOpen => returnedAt == null || returnedAt!.isEmpty;

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] as int?,
      asset: Asset.fromJson(json['asset'] as Map<String, dynamic>? ?? {}),
      employee: Employee.fromJson(json['employee'] as Map<String, dynamic>? ?? {}),
      assignedAt: json['assignedAt'] as String?,
      returnedAt: json['returnedAt'] as String?,
      notes: json['notes'] as String?,
    );
  }
}

class AssignmentRequest {
  const AssignmentRequest({
    required this.assetId,
    required this.employeeId,
    required this.assignedAt,
    this.notes,
  });

  final int assetId;
  final int employeeId;
  final String assignedAt;
  final String? notes;

  Map<String, dynamic> toJson() {
    return {
      'assetId': assetId,
      'employeeId': employeeId,
      'assignedAt': assignedAt,
      'notes': notes,
    };
  }
}
