import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../services/providers.dart';
import 'package:flutter/foundation.dart';
import '../../../modules/asset_model.dart';

class BasicInfoTab extends ConsumerStatefulWidget {
  final AssetMaster? existingAsset;
  const BasicInfoTab({super.key, this.existingAsset});

  @override
  ConsumerState<BasicInfoTab> createState() => BasicInfoTabState();
}

class BasicInfoTabState extends ConsumerState<BasicInfoTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final _assetIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _tagController = TextEditingController();
  final _serialController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _descController = TextEditingController();

  String? _selectedCategoryId;
  String? _selectedSubcategoryId;

  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  String? _existingImageUrl;

  @override
  void initState() {
    super.initState();

    if (widget.existingAsset != null) {
      final e = widget.existingAsset!;
      _assetIdController.text = e.assetId;
      _nameController.text = e.assetName;
      _tagController.text = e.assetTag;
      _serialController.text = e.assetSerialNumber;
      _brandController.text = e.brand;
      _modelController.text = e.model;
      _descController.text = e.description;

      _selectedCategoryId = e.assetCategory.isEmpty ? null : e.assetCategory;
      _selectedSubcategoryId = e.assetSubcategory.isEmpty
          ? null
          : e.assetSubcategory;
      _existingImageUrl = e.assetPhotoUrl.isEmpty ? null : e.assetPhotoUrl;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 70,
    );
    if (pickedFile != null) {
      setState(() {
        _selectedImage = pickedFile;
      });
    } else if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No image selected')));
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E3A8A),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.white),
              title: const Text(
                'Choose from Gallery',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.white),
              title: const Text(
                'Take a Photo',
                style: TextStyle(color: Colors.white),
              ),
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

  void _showImagePreview() {
    if (_selectedImage == null) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              panEnabled: true,
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: kIsWeb
                    ? Image.network(_selectedImage!.path, fit: BoxFit.contain)
                    : Image.file(
                        File(_selectedImage!.path),
                        fit: BoxFit.contain,
                      ),
              ),
            ),

            Positioned(
              top: 10,
              right: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool validateBasicInfo() {
    if (_assetIdController.text.isEmpty ||
        _nameController.text.isEmpty ||
        _selectedCategoryId == null ||
        _selectedSubcategoryId == null
        ) {
      return false;
    }
    return true;
  }

  Map<String, dynamic> getBasicInfoData() {
    return {
      'assetId': _assetIdController.text.trim(),
      'assetName': _nameController.text.trim(),
      'assetCategory': _selectedCategoryId,
      'assetSubcategory': _selectedSubcategoryId,
      'assetTag': _tagController.text.trim(),
      'brand': _brandController.text.trim(),
      'model': _modelController.text.trim(),
      'serialNumber': _serialController.text.trim(),
      'description': _descController.text.trim(),
      'imageFile': _selectedImage,
    };
  }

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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final parentsAsync = ref.watch(parentCategoriesStreamProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: _selectedImage != null
                    ? _showImagePreview
                    : _showPickerOptions,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white54),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: kIsWeb
                              ? Image.network(
                                  _selectedImage!.path,
                                  fit: BoxFit.cover,
                                )
                              : Image.file(
                                  File(_selectedImage!.path),
                                  fit: BoxFit.cover,
                                ),
                        )
                      : (_existingImageUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  _existingImageUrl!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo,
                                    size: 40,
                                    color: Colors.white70,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Tap to upload Asset Photo',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ],
                              )),
                ),
              ),

              if (_selectedImage != null)
                Positioned(
                  bottom: -8,
                  right: -8,
                  child: GestureDetector(
                    onTap: _showPickerOptions,
                    child: Material(
                      elevation: 6,
                      shape: const CircleBorder(),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Icon(
                          Icons.edit,
                          size: 20,
                          color: const Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),

          TextField(
            controller: _assetIdController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Asset ID (e.g., AST-00001)',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Asset Name',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),

          parentsAsync.when(
            loading: () => const CircularProgressIndicator(color: Colors.white),
            error: (e, s) =>
                Text('Error: $e', style: const TextStyle(color: Colors.red)),
            data: (snapshot) {
              return DropdownButtonFormField<String>(
                initialValue: _selectedCategoryId,
                dropdownColor: const Color(0xFF1E3A8A),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Asset Category',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white54),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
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
          const SizedBox(height: 16),

          if (_selectedCategoryId != null)
            ref
                .watch(subCategoriesStreamProvider(_selectedCategoryId!))
                .when(
                  loading: () =>
                      const CircularProgressIndicator(color: Colors.white),
                  error: (e, s) => Text(
                    'Error: $e',
                    style: const TextStyle(color: Colors.red),
                  ),
                  data: (snapshot) {
                    return DropdownButtonFormField<String>(
                      initialValue: _selectedSubcategoryId,
                      dropdownColor: const Color(0xFF1E3A8A),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Asset Subcategory',
                        labelStyle: TextStyle(color: Colors.white70),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white54),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white),
                        ),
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
          if (_selectedCategoryId != null) const SizedBox(height: 16),

          TextField(
            controller: _tagController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Asset Tag',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _brandController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Brand',
                    labelStyle: TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white54),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _modelController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Model',
                    labelStyle: TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white54),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _serialController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Serial Number',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descController,
            style: const TextStyle(color: Colors.white),
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
