import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../modules/parent_category_model.dart';

class AddParentCategoryForm extends StatefulWidget {
  final ParentCategory? categoryToEdit;

  const AddParentCategoryForm({super.key, this.categoryToEdit});

  @override
  State<AddParentCategoryForm> createState() => _AddParentCategoryFormState();
}

class _AddParentCategoryFormState extends State<AddParentCategoryForm> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _descController = TextEditingController();

  String _selectedStatus = 'Active';
  final List<String> _statusOptions = ['Active', 'Inactive'];

  @override
  void initState() {
    super.initState();
    if (widget.categoryToEdit != null) {
      _nameController.text = widget.categoryToEdit!.name;
      _codeController.text = widget.categoryToEdit!.code;
      _descController.text = widget.categoryToEdit!.description;

      _selectedStatus = widget.categoryToEdit!.status;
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
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.categoryToEdit == null
                ? 'Add New Category'
                : 'Edit Category',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Category Name (e.g., Furniture)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _codeController,
            decoration: const InputDecoration(
              labelText: 'Code (e.g., FURN)',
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
            items: _statusOptions.map((String status) {
              return DropdownMenuItem(value: status, child: Text(status));
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedStatus = newValue;
                });
              }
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
                if (_nameController.text.trim().isEmpty) return;

                if (widget.categoryToEdit == null) {
                  await FirestoreService().addParentCategory(
                    name: _nameController.text.trim(),
                    code: _codeController.text.trim(),
                    description: _descController.text.trim(),
                    status: _selectedStatus,
                  );
                } else {
                  await FirestoreService().updateParentCategory(
                    widget.categoryToEdit!.id,
                    _nameController.text.trim(),
                    _codeController.text.trim(),
                    _descController.text.trim(),
                    _selectedStatus,
                  );
                }

                if (context.mounted) Navigator.pop(context);
              },
              child: Text(
                widget.categoryToEdit == null
                    ? 'Save Category'
                    : 'Update Category',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
