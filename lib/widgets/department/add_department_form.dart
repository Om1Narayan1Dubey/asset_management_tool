import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../modules/department_model.dart';
import '../../services/firestore_service.dart';
import '../../services/providers.dart';

class AddDepartmentForm extends ConsumerStatefulWidget {
  
  final Department? existing;

  const AddDepartmentForm({super.key, this.existing});

  @override
  ConsumerState<AddDepartmentForm> createState() => _AddDepartmentFormState();
}

class _AddDepartmentFormState extends ConsumerState<AddDepartmentForm> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _headController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();

  String? _selectedLocation; 
  String _selectedStatus = 'Active';
  final List<String> _statusOptions = ['Active', 'Inactive'];

  bool _saving = false; 

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    
    final e = widget.existing;
    if (e != null) {
      _nameController.text = e.name;
      _codeController.text = e.code;
      _headController.text = e.head;
      _contactController.text = e.contactNumber;
      _emailController.text = e.email;
      _selectedLocation = e.location.isEmpty ? null : e.location;
      _selectedStatus = _statusOptions.contains(e.status) ? e.status : 'Active';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _headController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  
  bool _emailLooksValid(String email) {
    if (email.isEmpty) return true;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    
    final code = _codeController.text.trim().toUpperCase();
    final email = _emailController.text.trim();

    if (name.isEmpty || code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Department name and code are required.')),
      );
      return;
    }
    if (!_emailLooksValid(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );
      return;
    }

    setState(() => _saving = true);

    final duplicate = await FirestoreService()
        .departmentCodeExists(code, excludeDocId: widget.existing?.id);
    if (duplicate) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Code "$code" is already used by another department.')),
      );
      return;
    }

    if (_isEditing) {
      await FirestoreService().updateDepartment(
        docId: widget.existing!.id,
        name: name,
        code: code,
        head: _headController.text.trim(),
        location: _selectedLocation ?? '',
        contactNumber: _contactController.text.trim(),
        email: email,
        status: _selectedStatus,
      );
    } else {
      await FirestoreService().addDepartment(
        name: name,
        code: code,
        head: _headController.text.trim(),
        location: _selectedLocation ?? '',
        contactNumber: _contactController.text.trim(),
        email: email,
        status: _selectedStatus,
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    
    final locationsAsync = ref.watch(locationsStreamProvider);

    
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16, right: 16, top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isEditing ? 'Edit Department' : 'Add New Department',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: 'Department Name (e.g., IT Department)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                  labelText: 'Department Code (e.g., IT)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _headController,
              decoration: const InputDecoration(
                  labelText: 'Department Head', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),

            
            locationsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => Text('Could not load locations: $e'),
              data: (snapshot) {
                
                final names = snapshot.docs
                    .map((d) => (d.data() as Map<String, dynamic>)['name'] as String? ?? '')
                    .where((n) => n.isNotEmpty)
                    .toSet()
                    .toList();

                
                
                if (_selectedLocation != null && !names.contains(_selectedLocation)) {
                  names.add(_selectedLocation!);
                }

                return DropdownButtonFormField<String>(
                  value: _selectedLocation,
                  decoration: InputDecoration(
                    labelText: 'Location',
                    border: const OutlineInputBorder(),
                    helperText: names.isEmpty
                        ? 'No locations yet. Add one in Location Master first.'
                        : null,
                  ),
                  items: names
                      .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedLocation = value),
                );
              },
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'Contact Number', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                  labelText: 'Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                  labelText: 'Status', border: OutlineInputBorder()),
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
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _saving ? null : _save, 
                child: Text(_isEditing ? 'Update Department' : 'Save Department'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}