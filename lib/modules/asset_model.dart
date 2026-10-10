import 'package:cloud_firestore/cloud_firestore.dart';

class AssetMaster {
  final String id;
  final String assetId;
  final String assetName;
  final String assetCategory;
  final String assetSubcategory;
  final String assetTag;
  final String assetSerialNumber;
  final String brand;
  final String model;
  final String description;
  final String assetPhotoUrl;
  final String qrCodeUrl;
  final String barcodeUrl;
  final String createdBy;
  final DateTime createDate;

  final String vendor;
  final String orderNumber;
  final double purchaseCost;
  final DateTime? purchaseDate;

  final String location;
  final String department;

  final String status;
  final String statusRemarks;

  final String assignedTo;
  final String employeeId;
  final String assignmentDepartment;
  final DateTime? assignmentDate;
  final DateTime? expectedReturnDate;
  final String assignmentRemarks;

  AssetMaster({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.assetCategory,
    required this.assetSubcategory,
    required this.assetTag,
    required this.assetSerialNumber,
    required this.brand,
    required this.model,
    required this.description,
    required this.assetPhotoUrl,
    required this.qrCodeUrl,
    required this.barcodeUrl,
    required this.createdBy,
    required this.createDate,
    required this.vendor,
    required this.orderNumber,
    required this.purchaseCost,
    this.purchaseDate,

    required this.location,
    required this.department,
    required this.status,
    required this.assignedTo,
    required this.employeeId,
    required this.assignmentDepartment,
    this.assignmentDate,
    this.expectedReturnDate,
    required this.assignmentRemarks,
    required this.statusRemarks,
  });

  factory AssetMaster.fromFirestore(String docId, Map<String, dynamic> data) {
    return AssetMaster(
      id: docId,
      assetId: data['assetId'] ?? '',
      assetName: data['assetName'] ?? '',
      assetCategory: data['assetCategory'] ?? '',
      assetSubcategory: data['assetSubcategory'] ?? '',
      assetTag: data['assetTag'] ?? '',
      assetSerialNumber: data['assetSerialNumber'] ?? '',
      brand: data['brand'] ?? '',
      model: data['model'] ?? '',
      description: data['description'] ?? '',
      assetPhotoUrl: data['assetPhotoUrl'] ?? '',
      qrCodeUrl: data['qrCodeUrl'] ?? '',
      barcodeUrl: data['barcodeUrl'] ?? '',
      createdBy: data['createdBy'] ?? 'Admin',
      createDate:
          (data['createDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      vendor: data['vendor'] ?? '',
      orderNumber: data['orderNumber'] ?? '',
      purchaseCost: (data['purchaseCost'] ?? 0.0).toDouble(),
      purchaseDate: (data['purchaseDate'] as Timestamp?)?.toDate(),

      location: data['location'] ?? '',
      department: data['department'] ?? '',

      status: data['status'] ?? '',
      statusRemarks: data['statusRemarks'] ?? '',

      assignedTo: data['assignedTo'] ?? '',
      employeeId: data['employeeId'] ?? '',
      assignmentDepartment: data['assignmentDepartment'] ?? '',
      assignmentDate: (data['assignmentDate'] as Timestamp?)?.toDate(),
      expectedReturnDate: (data['expectedReturnDate'] as Timestamp?)?.toDate(),
      assignmentRemarks: data['assignmentRemarks'] ?? '',
    );
  }
}
