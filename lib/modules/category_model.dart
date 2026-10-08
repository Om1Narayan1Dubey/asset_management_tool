import 'package:cloud_firestore/cloud_firestore.dart';

class AssetCategory {
  final String id;
  final String name;
  final String code;
  final String description;
  final String status;
  final DateTime createDate;
  final String createdBy;
  final String parentCategoryId;

  AssetCategory({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.status,
    required this.createDate,
    required this.createdBy,
    required this.parentCategoryId,
  });

  factory AssetCategory.fromFirestore(String docId, Map<String, dynamic> data) {
    return AssetCategory(
      id: docId,
      name: data['name'] ?? 'Unknown Name',
      code: data['code'] ?? 'N/A',
      description: data['description'] ?? 'No description provided',
      status: data['status'] ?? 'Active',
      createDate: (data['createDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdBy: data['createdBy'] ?? 'System',
      parentCategoryId: data['parentCategoryId'] ?? '',
    );
  }
}