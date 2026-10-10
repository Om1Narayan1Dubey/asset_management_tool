import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

final parentCategoriesStreamProvider = StreamProvider<QuerySnapshot>((ref) {
  return FirebaseFirestore.instance
      .collection('parent_categories')
      .orderBy('createDate', descending: false)
      .snapshots();
});

final subCategoriesStreamProvider =
    StreamProvider.family<QuerySnapshot, String>((ref, parentId) {
      return FirebaseFirestore.instance
          .collection('sub_categories')
          .where('parentCategoryId', isEqualTo: parentId)
          .snapshots();
    });

final subCategoryCountProvider = StreamProvider.family<int, String>((
  ref,
  parentId,
) {
  return FirebaseFirestore.instance
      .collection('sub_categories')
      .where('parentCategoryId', isEqualTo: parentId)
      .snapshots()
      .map((snapshot) => snapshot.docs.length);
});

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final allSubCategoriesCountProvider = StreamProvider<int>((ref) {
  return FirebaseFirestore.instance
      .collection('sub_categories')
      .snapshots()
      .map((snapshot) => snapshot.docs.length);
});

final allSubCategoriesStreamProvider = StreamProvider<QuerySnapshot>((ref) {
  return FirebaseFirestore.instance.collection('sub_categories').snapshots();
});

final locationsStreamProvider = StreamProvider<QuerySnapshot>((ref) {
  return FirebaseFirestore.instance
      .collection('locations')
      .orderBy('createDate', descending: false)
      .snapshots();
});

final locationCountProvider = StreamProvider<int>((ref) {
  return FirebaseFirestore.instance
      .collection('locations')
      .snapshots()
      .map((snapshot) => snapshot.docs.length);
});

final departmentsStreamProvider = StreamProvider<QuerySnapshot>((ref) {
  return FirebaseFirestore.instance
      .collection('departments')
      .orderBy('createDate', descending: false)
      .snapshots();
});

final departmentCountProvider = StreamProvider<int>((ref) {
  return FirebaseFirestore.instance
      .collection('departments')
      .snapshots()
      .map((snapshot) => snapshot.docs.length);
});

final assetsStreamProvider = StreamProvider<QuerySnapshot>((ref) {
  return FirebaseFirestore.instance
      .collection('assets')
      .orderBy('createDate', descending: true)
      .snapshots();
});
