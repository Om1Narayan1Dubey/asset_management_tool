import 'package:cloud_firestore/cloud_firestore.dart';

class Department {
  final String id;             
  final String name;           
  final String code;           
  final String head;           
  final String location;       
  final String contactNumber;  
  final String email;          
  final String status;         
  final String createdBy;      
  final DateTime createDate;

  Department({
    required this.id,
    required this.name,
    required this.code,
    required this.head,
    required this.location,
    required this.contactNumber,
    required this.email,
    required this.status,
    required this.createdBy,
    required this.createDate,
  });

  factory Department.fromFirestore(String docId, Map<String, dynamic> data) {
    return Department(
      id: docId,
      name: data['name'] ?? 'Unnamed Department',
      code: data['code'] ?? 'N/A',
      head: data['head'] ?? '',
      location: data['location'] ?? '',
      contactNumber: data['contactNumber'] ?? '',
      email: data['email'] ?? '',
      status: data['status'] ?? 'Active',
      createdBy: data['createdBy'] ?? 'System',
      createDate: (data['createDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}