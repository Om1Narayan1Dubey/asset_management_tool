import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
