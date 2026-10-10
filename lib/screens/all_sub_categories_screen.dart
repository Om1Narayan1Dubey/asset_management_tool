import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../modules/category_model.dart';
import '../services/providers.dart';
import '../services/firestore_service.dart';
import '../widgets/category/category_card.dart';
import '../widgets/category/add_category_form.dart';
import '../widgets/decoration/decorative_background.dart';

class AllSubCategoriesScreen extends ConsumerWidget {
  const AllSubCategoriesScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, AssetCategory item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Sub Category?'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirestoreService().deleteSubCategory(item.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allSubsAsync = ref.watch(allSubCategoriesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Sub Categories'),
        elevation: 0,
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
      ),
      body: DecorativeBackground(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: allSubsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            error: (err, stack) => Center(
              child: Text(
                'Error: $err',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            data: (snapshot) {
              if (snapshot.docs.isEmpty) {
                return const Center(
                  child: Text(
                    'No sub categories exist yet.',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                );
              }

              final docs = [...snapshot.docs]
                ..sort((a, b) {
                  final aDate =
                      (a.data() as Map<String, dynamic>)['createDate']
                          as Timestamp?;
                  final bDate =
                      (b.data() as Map<String, dynamic>)['createDate']
                          as Timestamp?;
                  if (aDate == null) return 1;
                  if (bDate == null) return -1;
                  return aDate.compareTo(bDate);
                });

              return ListView.separated(
                itemCount: docs.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final item = AssetCategory.fromFirestore(
                    doc.id,
                    doc.data() as Map<String, dynamic>,
                  );

                  return CategoryCard(
                    category: item,
                    onDelete: () => _confirmDelete(context, item),
                    onEdit: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (context) => AddCategoryForm(
                          initialParentId: item.parentCategoryId,
                          categoryToEdit: item,
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Color(0xFF1E3A8A)),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),

            builder: (context) => const AddCategoryForm(),
          );
        },
      ),
    );
  }
}
