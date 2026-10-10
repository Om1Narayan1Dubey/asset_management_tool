import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modules/department_model.dart';
import '../services/providers.dart';
import '../services/firestore_service.dart';
import '../widgets/department/department_card.dart';
import '../widgets/department/add_department_form.dart';
import '../widgets/decoration/decorative_background.dart';

class DepartmentScreen extends ConsumerWidget {
  const DepartmentScreen({super.key});

  void _openForm(BuildContext context, {Department? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AddDepartmentForm(existing: existing),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Department dept) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Department?'),
        content: Text('Are you sure you want to delete "${dept.name}"?'),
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
      await FirestoreService().deleteDepartment(dept.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final departmentsAsync = ref.watch(departmentsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Department Master'),
        elevation: 0,
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
      ),
      body: DecorativeBackground(
        child: departmentsAsync.when(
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
                  'No departments yet.\nTap + to add one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: snapshot.docs.length,
              itemBuilder: (context, index) {
                final doc = snapshot.docs[index];
                final dept = Department.fromFirestore(
                  doc.id,
                  doc.data() as Map<String, dynamic>,
                );

                return DepartmentCard(
                  department: dept,
                  onEdit: () => _openForm(context, existing: dept),
                  onDelete: () => _confirmDelete(context, dept),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Color(0xFF1E3A8A)),
        onPressed: () => _openForm(context),
      ),
    );
  }
}
