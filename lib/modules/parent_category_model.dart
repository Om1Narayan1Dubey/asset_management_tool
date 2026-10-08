import 'package:cloud_firestore/cloud_firestore.dart';

class ParentCategory {
  final String id;
  final String name;
  final String code;
  final String description;
  final String status;
  final String createdBy;
  final DateTime createDate;

  ParentCategory({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.status,
    required this.createdBy,
    required this.createDate,
  });

  factory ParentCategory.fromFirestore(String docId, Map<String, dynamic> data) {
    return ParentCategory(
      id: docId,
      name: data['name'] ?? 'Unnamed Category',
      code: data['code'] ?? 'N/A',
      description: data['description'] ?? 'No description provided',
      status: data['status'] ?? 'Active',
      createdBy: data['createdBy'] ?? 'System',
      createDate: (data['createDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}