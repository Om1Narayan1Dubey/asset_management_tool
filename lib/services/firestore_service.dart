import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> addParentCategory({
    required String name,
    required String code,
    required String description,
    required String status,
  }) async {
    try {
      await _db.collection('parent_categories').add({
        'name': name,
        'code': code,
        'description': description,
        'status': status,
        'createdBy': 'Admin',
        'createDate': FieldValue.serverTimestamp(),
      });
      print("Parent category added successfully!");
    } catch (e) {
      print("Error adding parent category: $e");
    }
  }

  Future<void> updateParentCategory(
    String docId,
    String newName,
    String newCode,
    String newDescription,
    String newStatus,
  ) async {
    try {
      await _db.collection('parent_categories').doc(docId).update({
        'name': newName,
        'code': newCode,
        'description': newDescription,
        'status': newStatus,
      });
      print("Parent category updated successfully!");
    } catch (e) {
      print("Error updating parent category: $e");
    }
  }

  Future<void> deleteParentCategory(String docId) async {
    try {
      await _db.collection('parent_categories').doc(docId).delete();
      print("Parent category deleted successfully!");
    } catch (e) {
      print("Error deleting parent category: $e");
    }
  }

  Future<void> addSubCategory({
    required String name,
    required String code,
    required String description,
    required String status,
    required String parentCategoryId,
  }) async {
    try {
      await _db.collection('sub_categories').add({
        'name': name,
        'code': code,
        'description': description,
        'status': status,
        'parentCategoryId': parentCategoryId,
        'createdBy': 'Admin',
        'createDate': FieldValue.serverTimestamp(),
      });
      print("Sub category added successfully!");
    } catch (e) {
      print("Error adding sub category: $e");
    }
  }

  Future<void> deleteSubCategory(String docId) async {
    try {
      await _db.collection('sub_categories').doc(docId).delete();
      print("Sub category deleted successfully!");
    } catch (e) {
      print("Error deleting sub category: $e");
    }
  }

  Future<int> countSubCategories(String parentId) async {
    final snap = await _db
        .collection('sub_categories')
        .where('parentCategoryId', isEqualTo: parentId)
        .count()
        .get();
    return snap.count ?? 0;
  }

  Future<void> updateSubCategory({
    required String docId,
    required String name,
    required String code,
    required String description,
    required String status,
  }) async {
    try {
      await _db.collection('sub_categories').doc(docId).update({
        'name': name,
        'code': code,
        'description': description,
        'status': status,
      });
      print("Sub category updated successfully!");
    } catch (e) {
      print("Error updating sub category: $e");
    }
  }

  Future<void> addLocation({
    required String name,
    required String code,
    required String building,
    required String floor,
    required String room,
    required String address,
    required String contactPerson,
    required String status,
  }) async {
    try {
      await _db.collection('locations').add({
        'name': name,
        'code': code,
        'building': building,
        'floor': floor,
        'room': room,
        'address': address,
        'contactPerson': contactPerson,
        'status': status,
        'createdBy': 'Admin',
        'createDate': FieldValue.serverTimestamp(),
      });
      print("Location added successfully!");
    } catch (e) {
      print("Error adding location: $e");
    }
  }

  Future<void> updateLocation({
    required String docId,
    required String name,
    required String code,
    required String building,
    required String floor,
    required String room,
    required String address,
    required String contactPerson,
    required String status,
    String buildingId = '',
  }) async {
    try {
      await _db.collection('locations').doc(docId).update({
        'name': name,
        'code': code,
        'building': building,
        'floor': floor,
        'room': room,
        'address': address,
        'contactPerson': contactPerson,
        'status': status,
      });
      print("Location updated successfully!");
    } catch (e) {
      print("Error updating location: $e");
    }
  }

  Future<void> deleteLocation(String docId) async {
    try {
      await _db.collection('locations').doc(docId).delete();
      print("Location deleted successfully!");
    } catch (e) {
      print("Error deleting location: $e");
    }
  }

  Future<bool> locationCodeExists(String code, {String? excludeDocId}) async {
    final snap = await _db
        .collection('locations')
        .where('code', isEqualTo: code)
        .get();
    return snap.docs.any((d) => d.id != excludeDocId);
  }

  Future<void> addDepartment({
    required String name,
    required String code,
    required String head,
    required String location,
    required String contactNumber,
    required String email,
    required String status,
  }) async {
    try {
      await _db.collection('departments').add({
        'name': name,
        'code': code,
        'head': head,
        'location': location,
        'contactNumber': contactNumber,
        'email': email,
        'status': status,
        'createdBy': 'Admin',
        'createDate': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Error adding department: $e");
    }
  }

  Future<void> updateDepartment({
    required String docId,
    required String name,
    required String code,
    required String head,
    required String location,
    required String contactNumber,
    required String email,
    required String status,
  }) async {
    try {
      await _db.collection('departments').doc(docId).update({
        'name': name,
        'code': code,
        'head': head,
        'location': location,
        'contactNumber': contactNumber,
        'email': email,
        'status': status,
      });
    } catch (e) {
      print("Error updating department: $e");
    }
  }

  Future<void> deleteDepartment(String docId) async {
    try {
      await _db.collection('departments').doc(docId).delete();
    } catch (e) {
      print("Error deleting department: $e");
    }
  }

  Future<bool> departmentCodeExists(String code, {String? excludeDocId}) async {
    final snap = await _db
        .collection('departments')
        .where('code', isEqualTo: code)
        .get();
    return snap.docs.any((d) => d.id != excludeDocId);
  }

  Future<String?> uploadAssetPhoto(XFile imageFile, String assetId) async {
    try {
      final storageRef = FirebaseStorage.instance.ref().child('asset_photos/$assetId.jpg');
      final rawData = await imageFile.readAsBytes();

      
      final metadata = SettableMetadata(contentType: 'image/jpeg');

      
      final uploadTask = await storageRef.putData(rawData, metadata);

      if (uploadTask.state == TaskState.success) {
        return await uploadTask.ref.getDownloadURL();
      } else {
        throw Exception("Upload failed to complete. State: ${uploadTask.state}");
      }
    } catch (e) {
      throw Exception("Photo Upload Error: $e");
    }
  }

  Future<void> addAsset({
    required String assetId,
    required String assetName,
    required String assetCategory,
    required String assetSubcategory,
    required String assetTag,
    required String assetSerialNumber,
    required String brand,
    required String model,
    required String description,
    required String assetPhotoUrl,
    required String vendor,
    required String orderNumber,
    required double purchaseCost,
    DateTime? purchaseDate,
    required String location,
    required String department,
    required String status,
    required String statusRemarks,
    required String assignedTo,
    required String employeeId,
    required String assignmentDepartment,
    DateTime? assignmentDate,
    DateTime? expectedReturnDate,
    required String assignmentRemarks,
  }) async {
    try {
      await _db.collection('assets').add({
        'assetId': assetId,
        'assetName': assetName,
        'assetCategory': assetCategory,
        'assetSubcategory': assetSubcategory,
        'assetTag': assetTag,
        'assetSerialNumber': assetSerialNumber,
        'brand': brand,
        'model': model,
        'description': description,
        'assetPhotoUrl': assetPhotoUrl,
        'qrCodeUrl': assetTag,
        'barcodeUrl': assetTag,
        'createdBy': 'Admin',
        'createDate': FieldValue.serverTimestamp(),
        'vendor': vendor,
        'orderNumber': orderNumber,
        'purchaseCost': purchaseCost,
        'purchaseDate': purchaseDate != null ? Timestamp.fromDate(purchaseDate) : null,
        'location': location,
        'department': department,
        'status': status,
        'statusRemarks': statusRemarks,
        'assignedTo': assignedTo,
        'employeeId': employeeId,
        'assignmentDepartment': assignmentDepartment,
        'assignmentDate': assignmentDate != null ? Timestamp.fromDate(assignmentDate) : null,
        'expectedReturnDate': expectedReturnDate != null ? Timestamp.fromDate(expectedReturnDate) : null,
        'assignmentRemarks': assignmentRemarks,
      });
      if (kDebugMode) {
        print("Asset added successfully!");
      }
    } catch (e) {
      throw Exception(
        "Database Error: Check Firebase Security Rules. Details: $e",
      );
    }
  }

  Future<void> updateAsset({
    required String docId,
    required String assetId,
    required String assetName,
    required String assetCategory,
    required String assetSubcategory,
    required String assetTag,
    required String assetSerialNumber,
    required String brand,
    required String model,
    required String description,
    required String assetPhotoUrl,
    required String vendor,
    required String orderNumber,
    required double purchaseCost,
    DateTime? purchaseDate,
    required String location,
    required String department,
    required String status,
    required String statusRemarks,
    required String assignedTo,
    required String employeeId,
    required String assignmentDepartment,
    DateTime? assignmentDate,
    DateTime? expectedReturnDate,
    required String assignmentRemarks,
  }) async {
    try {
      await _db.collection('assets').doc(docId).update({
        'assetId': assetId,
        'assetName': assetName,
        'assetCategory': assetCategory,
        'assetSubcategory': assetSubcategory,
        'assetTag': assetTag,
        'assetSerialNumber': assetSerialNumber,
        'brand': brand,
        'model': model,
        'description': description,
        'assetPhotoUrl': assetPhotoUrl,
        'vendor': vendor,
        'orderNumber': orderNumber,
        'purchaseCost': purchaseCost,
        'purchaseDate': purchaseDate != null ? Timestamp.fromDate(purchaseDate) : null,
        'location': location,
        'department': department,
        'status': status,
        'statusRemarks': statusRemarks,
        'assignedTo': assignedTo,
        'employeeId': employeeId,
        'assignmentDepartment': assignmentDepartment,
        'assignmentDate': assignmentDate != null ? Timestamp.fromDate(assignmentDate) : null,
        'expectedReturnDate': expectedReturnDate != null ? Timestamp.fromDate(expectedReturnDate) : null,
        'assignmentRemarks': assignmentRemarks,

      });
      print("Asset updated successfully!");
    } catch (e) {
      throw Exception(
        "Database Error: Check Firebase Security Rules. Details: $e",
      );
    }
  }
}
