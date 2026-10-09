import 'package:cloud_firestore/cloud_firestore.dart';

class AssetLocation {
  final String id;
  final String name;
  final String code;
  final String building;
  final String floor;
  final String room;
  final String address;
  final String contactPerson;
  final String status;
  final String createdBy;
  final DateTime createDate;


  AssetLocation({
    required this.id,
    required this.name,
    required this.code,
    required this.building,
    required this.floor,
    required this.room,
    required this.address,
    required this.contactPerson,
    required this.status,
    required this.createdBy,
    required this.createDate,
  });

  factory AssetLocation.fromFirestore(String docId, Map<String, dynamic> data) {
    return AssetLocation(
      id: docId,
      name: data['name'] ?? 'Unnamed Location',
      code: data['code'] ?? 'N/A',
      building: data['building'] ?? '',
      floor: data['floor'] ?? '',
      room: data['room'] ?? '',
      address: data['address'] ?? '',
      contactPerson: data['contactPerson'] ?? '',
      status: data['status'] ?? 'Active',
      createdBy: data['createdBy'] ?? 'Admin',
      createDate: (data['createDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}