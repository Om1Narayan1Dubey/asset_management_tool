import 'package:flutter/material.dart';
import '../../modules/location_model.dart';
import '../../services/firestore_service.dart';

class AddLocationForm extends StatefulWidget {
  final AssetLocation? existing;

  const AddLocationForm({super.key, this.existing});

  @override
  State<AddLocationForm> createState() => _AddLocationFormState();
}

class _AddLocationFormState extends State<AddLocationForm> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _buildingController = TextEditingController();
  final _floorController = TextEditingController();
  final _roomController = TextEditingController();
  final _addressController = TextEditingController();
  final _contactController = TextEditingController();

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
      _buildingController.text = e.building;
      _floorController.text = e.floor;
      _roomController.text = e.room;
      _addressController.text = e.address;
      _contactController.text = e.contactPerson;
      _selectedStatus = _statusOptions.contains(e.status) ? e.status : 'Active';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _buildingController.dispose();
    _floorController.dispose();
    _roomController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();

    final code = _codeController.text.trim().toUpperCase();

    if (name.isEmpty || code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location name and code are required.')),
      );
      return;
    }

    setState(() => _saving = true);

    final duplicate = await FirestoreService().locationCodeExists(
      code,
      excludeDocId: widget.existing?.id,
    );
    if (duplicate) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Code "$code" is already used by another location.'),
        ),
      );
      return;
    }

    if (_isEditing) {
      await FirestoreService().updateLocation(
        docId: widget.existing!.id,
        name: name,
        code: code,
        building: _buildingController.text.trim(),
        floor: _floorController.text.trim(),
        room: _roomController.text.trim(),
        address: _addressController.text.trim(),
        contactPerson: _contactController.text.trim(),
        status: _selectedStatus,
      );
    } else {
      await FirestoreService().addLocation(
        name: name,
        code: code,
        building: _buildingController.text.trim(),
        floor: _floorController.text.trim(),
        room: _roomController.text.trim(),
        address: _addressController.text.trim(),
        contactPerson: _contactController.text.trim(),
        status: _selectedStatus,
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
            Text(
              _isEditing ? 'Edit Location' : 'Add New Location',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Location Name (e.g., Computer Lab 1)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'Location Code (e.g., MB-CL1)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _buildingController,
              decoration: const InputDecoration(
                labelText: 'Building (e.g., Main Building)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _floorController,
                    decoration: const InputDecoration(
                      labelText: 'Floor',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _roomController,
                    decoration: const InputDecoration(
                      labelText: 'Room / Area',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _contactController,
              decoration: const InputDecoration(
                labelText: 'Contact Person',
                border: OutlineInputBorder(),
              ),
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
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _saving ? null : _save,
                child: Text(_isEditing ? 'Update Location' : 'Save Location'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
