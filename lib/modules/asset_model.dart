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
    );
  }
}
