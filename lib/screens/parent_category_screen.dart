import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modules/parent_category_model.dart';
import '../services/providers.dart';
import '../services/firestore_service.dart';
import '../widgets/parent_category_card.dart';
import '../widgets/add_parent_category_form.dart';
import 'sub_category_screen.dart';
import '../widgets/decorative_background.dart';

class ParentCategoryScreen extends ConsumerWidget {
  const ParentCategoryScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    ParentCategory category,
  ) async {
    final subCount = await FirestoreService().countSubCategories(category.id);
    if (!context.mounted) return;

    if (subCount > 0) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cannot delete'),
          content: Text(
            '"${category.name}" still has $subCount sub '
            '${subCount == 1 ? 'category' : 'categories'}.\n\n'
            'Delete them first, then delete this category.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Category?'),
        content: Text('Are you sure you want to delete "${category.name}"?'),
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
      await FirestoreService().deleteParentCategory(category.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parentsAsync = ref.watch(parentCategoriesStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        elevation: 0,
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Logout?'),
                  content: const Text('You will need to sign in again.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                await ref.read(firebaseAuthProvider).signOut();
              }
            },
          ),
        ],
      ),
      body: DecorativeBackground(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: parentsAsync.when(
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
                    'No categories yet. Tap + to create one.',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                );
              }

              return GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.8,
                ),
                itemCount: snapshot.docs.length,
                itemBuilder: (context, index) {
                  final doc = snapshot.docs[index];
                  final category = ParentCategory.fromFirestore(
                    doc.id,
                    doc.data() as Map<String, dynamic>,
                  );

                  return Consumer(
                    builder: (context, ref, _) {
                      final count =
                          ref
                              .watch(subCategoryCountProvider(category.id))
                              .value ??
                          0;

                      return ParentCategoryCard(
                        category: category,
                        subCount: count,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  SubCategoryScreen(parent: category),
                            ),
                          );
                        },
                        onDelete: () => _confirmDelete(context, category),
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
            builder: (context) => const AddParentCategoryForm(),
          );
        },
      ),
    );
  }
}
