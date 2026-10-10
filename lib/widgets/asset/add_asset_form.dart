import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/firestore_service.dart';
import '../../services/providers.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class AddAssetForm extends ConsumerStatefulWidget {
  const AddAssetForm({super.key});

  @override
  ConsumerState<AddAssetForm> createState() => _AddAssetFormState();
}

class _AddAssetFormState extends ConsumerState<AddAssetForm> {
  final _assetIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _tagController = TextEditingController();
  final _serialController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _descController = TextEditingController();

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  String? _selectedCategoryId;
  String? _selectedSubcategoryId;

  @override
  void dispose() {
    _assetIdController.dispose();
    _nameController.dispose();
    _tagController.dispose();
    _serialController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 70,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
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
              'Add New Asset',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            GestureDetector(
              onTap: _showPickerOptions,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[400]!),
                ),

                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_selectedImage!, fit: BoxFit.cover),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                          SizedBox(height: 8),
                          Text(
                            'Tap to upload Asset Photo',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _assetIdController,
              decoration: const InputDecoration(
                labelText: 'Asset ID (e.g., AST-00001)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Asset Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            parentsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (e, s) => Text('Error: $e'),
              data: (snapshot) {
                return DropdownButtonFormField<String>(
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(
                    labelText: 'Asset Category',
                    border: OutlineInputBorder(),
                  ),
                  items: snapshot.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return DropdownMenuItem(
                      value: doc.id,
                      child: Text(data['name'] ?? 'Unnamed'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategoryId = value;
                      _selectedSubcategoryId = null;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 12),

            if (_selectedCategoryId != null)
              ref
                  .watch(subCategoriesStreamProvider(_selectedCategoryId!))
                  .when(
                    loading: () => const LinearProgressIndicator(),
                    error: (e, s) => Text('Error: $e'),
                    data: (snapshot) {
                      return DropdownButtonFormField<String>(
                        value: _selectedSubcategoryId,
                        decoration: const InputDecoration(
                          labelText: 'Asset Subcategory',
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
                            setState(() => _selectedSubcategoryId = value),
                      );
                    },
                  ),
            if (_selectedCategoryId != null) const SizedBox(height: 12),

            TextField(
              controller: _tagController,
              decoration: const InputDecoration(
                labelText: 'Asset Tag (e.g., TAG-00001)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _brandController,
                    decoration: const InputDecoration(
                      labelText: 'Brand',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _modelController,
                    decoration: const InputDecoration(
                      labelText: 'Model',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _serialController,
              decoration: const InputDecoration(
                labelText: 'Serial Number',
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
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _isUploading
                    ? null
                    : () async {
                        if (_assetIdController.text.isEmpty ||
                            _nameController.text.isEmpty ||
                            _selectedCategoryId == null ||
                            _selectedSubcategoryId == null) {
                          return;
                        }
                        setState(() {
                          _isUploading = true;
                        });

                        String photoUrl = '';
                        if (_selectedImage != null) {
                          final url = await FirestoreService().uploadAssetPhoto(
                            _selectedImage!,
                            _assetIdController.text.trim(),
                          );
                          if (url != null) photoUrl = url;
                        }
                        await FirestoreService().addAsset(
                          assetId: _assetIdController.text.trim(),
                          assetName: _nameController.text.trim(),
                          assetCategory: _selectedCategoryId!,
                          assetSubcategory: _selectedSubcategoryId!,
                          assetTag: _tagController.text.trim(),
                          assetSerialNumber: _serialController.text.trim(),
                          brand: _brandController.text.trim(),
                          model: _modelController.text.trim(),
                          description: _descController.text.trim(),
                          assetPhotoUrl: photoUrl,
                        );
                        if (context.mounted) Navigator.pop(context);
                      },

                child: _isUploading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Save Asset', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
