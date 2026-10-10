import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../asset/tabs/basic_info_tab.dart';
import '../decoration/decorative_background.dart';
import '../../modules/asset_model.dart';

class AddAssetForm extends StatefulWidget {
  final AssetMaster? existingAsset;
  const AddAssetForm({super.key, this.existingAsset});

  @override
  State<AddAssetForm> createState() => _AddAssetFormState();
}

class _AddAssetFormState extends State<AddAssetForm> {
  final GlobalKey<BasicInfoTabState> _basicInfoKey =
      GlobalKey<BasicInfoTabState>();

  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.existingAsset == null
                ? 'Add Asset'
                : 'Update Asset Information',
          ),
          backgroundColor: const Color(0xFF1E3A8A),
          foregroundColor: Colors.white,
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,

            tabs: [
              Tab(text: 'Basic Info'),
              Tab(text: 'Purchase Info'),
              Tab(text: 'Location Info'),
              Tab(text: 'Asset Status'),
              Tab(text: 'Assignment Info'),
            ],
          ),
        ),
        body: DecorativeBackground(
          child: Column(
            children: [
              Expanded(
                child: TabBarView(
                  children: [
                    BasicInfoTab(
                      key: _basicInfoKey,
                      existingAsset: widget.existingAsset,
                    ),

                    const Center(
                      child: Text(
                        'Purchase Info Form Goes Here',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Location Info Form Goes Here',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Asset Status Form Goes Here',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    const Center(
                      child: Text(
                        'Assignment Info Form Goes Here',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              SafeArea(
                bottom: true,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A8A),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Colors.white24, width: 1),
                      ),
                      onPressed: _isSaving
                          ? null
                          : () async {
                              final basicState = _basicInfoKey.currentState;

                              if (basicState == null ||
                                  !basicState.validateBasicInfo()) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please fill all required Basic Info fields!',
                                    ),
                                  ),
                                );
                                return;
                              }

                              setState(() => _isSaving = true);

                              try {
                                final basicData = basicState.getBasicInfoData();

                                String photoUrl =
                                    widget.existingAsset?.assetPhotoUrl ?? '';

                                if (basicData['imageFile'] != null) {
                                  final url = await FirestoreService()
                                      .uploadAssetPhoto(
                                        basicData['imageFile'],
                                        basicData['assetId'],
                                      );
                                  if (url != null) photoUrl = url;
                                }

                                if (widget.existingAsset == null) {
                                  await FirestoreService().addAsset(
                                    assetId: basicData['assetId'],
                                    assetName: basicData['assetName'],
                                    assetCategory: basicData['assetCategory'],
                                    assetSubcategory:
                                        basicData['assetSubcategory'],
                                    assetTag: basicData['assetTag'],
                                    assetSerialNumber:
                                        basicData['serialNumber'],
                                    brand: basicData['brand'],
                                    model: basicData['model'],
                                    description: basicData['description'],
                                    assetPhotoUrl: photoUrl,
                                  );
                                } else {
                                  await FirestoreService().updateAsset(
                                    docId: widget.existingAsset!.id,
                                    assetId: basicData['assetId'],
                                    assetName: basicData['assetName'],
                                    assetCategory: basicData['assetCategory'],
                                    assetSubcategory:
                                        basicData['assetSubcategory'],
                                    assetTag: basicData['assetTag'],
                                    assetSerialNumber:
                                        basicData['serialNumber'],
                                    brand: basicData['brand'],
                                    model: basicData['model'],
                                    description: basicData['description'],
                                    assetPhotoUrl: photoUrl,
                                  );
                                }

                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Asset Saved Successfully!',
                                      ),
                                    ),
                                  );
                                  Navigator.pop(context);
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Error: $e')),
                                  );
                                }
                              } finally {
                                if (mounted) setState(() => _isSaving = false);
                              }
                            },
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Save and change',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
