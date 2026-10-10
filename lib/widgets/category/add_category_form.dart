import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/firestore_service.dart';
import '../../services/providers.dart';
import '../../modules/category_model.dart';

class AddCategoryForm extends ConsumerStatefulWidget {
  final String? initialParentId;
  final AssetCategory? categoryToEdit;

  const AddCategoryForm({super.key, this.initialParentId, this.categoryToEdit});
  @override
  ConsumerState<AddCategoryForm> createState() => _AddCategoryFormState();
}

class _AddCategoryFormState extends ConsumerState<AddCategoryForm> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _descController = TextEditingController();

  String _selectedStatus = 'Active';
  final List<String> _statusOptions = ['Active', 'Inactive'];
  String? _selectedParentId;

  @override
  void initState() {
    super.initState();
    _selectedParentId = widget.initialParentId;

    if (widget.categoryToEdit != null) {
      _nameController.text = widget.categoryToEdit!.name;
      _codeController.text = widget.categoryToEdit!.code;
      _descController.text = widget.categoryToEdit!.description;
      _selectedStatus = widget.categoryToEdit!.status;
      _selectedParentId = widget.categoryToEdit!.parentCategoryId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parentsAsync = ref.watch(parentCategoriesStreamProvider);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Add New Sub Category',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            parentsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => Text('Could not load categories: $e'),
              data: (snapshot) {
                return DropdownButtonFormField<String>(
                  value: _selectedParentId,
                  decoration: const InputDecoration(
                    labelText: 'Parent Category',
                    border: OutlineInputBorder(),
                  ),
                  items: snapshot.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text(data['name'] ?? 'Unnamed'),
                    );
                  }).toList(),
                  onChanged: (value) =>
                      setState(() => _selectedParentId = value),
                );
              },
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Sub Category Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'Code (e.g., FURN-001)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: _statusOptions
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedStatus = value);
              },
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (_selectedParentId == null ||
                      _nameController.text.trim().isEmpty)
                    return;

                  if (widget.categoryToEdit == null) {
                    await FirestoreService().addSubCategory(
                      name: _nameController.text.trim(),
                      code: _codeController.text.trim(),
                      description: _descController.text.trim(),
                      status: _selectedStatus,
                      parentCategoryId: _selectedParentId!,
                    );
                  } else {
                    await FirestoreService().updateSubCategory(
                      docId: widget.categoryToEdit!.id,
                      name: _nameController.text.trim(),
                      code: _codeController.text.trim(),
                      description: _descController.text.trim(),
                      status: _selectedStatus,
                    );
                  }

                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Save Sub Category'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
