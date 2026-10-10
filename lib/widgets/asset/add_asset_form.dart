import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../asset/tabs/basic_info_tab.dart';
import '../decoration/decorative_background.dart';
import '../../modules/asset_model.dart';
import '../asset/tabs/purchase_info_tab.dart';
import '../asset/tabs/location_info_tab.dart';
import '../asset/tabs/asset_status_tab.dart';
import '../asset/tabs/assignment_info_tab.dart';

class AddAssetForm extends StatefulWidget {
  final AssetMaster? existingAsset;
  const AddAssetForm({super.key, this.existingAsset});

  @override
  State<AddAssetForm> createState() => _AddAssetFormState();
}

class _AddAssetFormState extends State<AddAssetForm> {
  final GlobalKey<BasicInfoTabState> _basicInfoKey =
  GlobalKey<BasicInfoTabState>();
  final GlobalKey<PurchaseInfoTabState> _purchaseInfoKey =
  GlobalKey<PurchaseInfoTabState>();
  final GlobalKey<LocationInfoTabState> _locationInfoKey =
  GlobalKey<LocationInfoTabState>();
  final GlobalKey<AssetStatusTabState> _statusInfoKey =
  GlobalKey<AssetStatusTabState>();
  final GlobalKey<AssignmentInfoTabState> _assignmentInfoKey =
  GlobalKey<AssignmentInfoTabState>();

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
                    PurchaseInfoTab(
                      key: _purchaseInfoKey,
                      existingAsset: widget.existingAsset,
                    ),
                    LocationInfoTab(
                      key: _locationInfoKey,
                      existingAsset: widget.existingAsset,
                    ),
                    AssetStatusTab(
                      key: _statusInfoKey,
                      existingAsset: widget.existingAsset,
                    ),
                    AssignmentInfoTab(
                      key: _assignmentInfoKey,
                      existingAsset: widget.existingAsset,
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
                        final purchaseState =
                            _purchaseInfoKey.currentState;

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
                          final statusState = _statusInfoKey.currentState;
                          final locationState =
                              _locationInfoKey.currentState;
                          final assignmentState =
                              _assignmentInfoKey.currentState;

                          final purchaseData =
                              purchaseState?.getPurchaseInfoData() ??
                                  {
                                    'vendor': '',
                                    'orderNumber': '',
                                    'purchaseCost': 0.0,
                                    'purchaseDate': null,
                                  };

                          final locationData =
                              locationState?.getLocationInfoData() ??
                                  {'location': '', 'department': ''};

                          final statusData =
                              statusState?.getAssetStatusData() ??
                                  {'status': 'Available', 'statusRemarks': ''};

                          final assignmentData =
                              assignmentState?.getAssignmentInfoData() ??
                                  {
                                    'assignedTo': '',
                                    'employeeId': '',
                                    'assignmentDepartment': '',
                                    'assignmentDate': null,
                                    'expectedReturnDate': null,
                                    'assignmentRemarks': '',
                                  };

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
                              vendor: purchaseData['vendor'],
                              orderNumber: purchaseData['orderNumber'],
                              purchaseCost: purchaseData['purchaseCost'],
                              purchaseDate: purchaseData['purchaseDate'],
                              location: locationData['location'],
                              department: locationData['department'],
                              status: statusData['status'],
                              statusRemarks: statusData['statusRemarks'],
                              assignedTo: assignmentData['assignedTo'],
                              employeeId: assignmentData['employeeId'],
                              assignmentDepartment:
                              assignmentData['assignmentDepartment'],
                              assignmentDate:
                              assignmentData['assignmentDate'],
                              expectedReturnDate:
                              assignmentData['expectedReturnDate'],
                              assignmentRemarks:
                              assignmentData['assignmentRemarks'],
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
                              vendor: purchaseData['vendor'],
                              orderNumber: purchaseData['orderNumber'],
                              purchaseCost: purchaseData['purchaseCost'],
                              purchaseDate: purchaseData['purchaseDate'],
                              location: locationData['location'],
                              department: locationData['department'],
                              status: statusData['status'],
                              statusRemarks: statusData['statusRemarks'],
                              assignedTo: assignmentData['assignedTo'],
                              employeeId: assignmentData['employeeId'],
                              assignmentDepartment:
                              assignmentData['assignmentDepartment'],
                              assignmentDate:
                              assignmentData['assignmentDate'],
                              expectedReturnDate:
                              assignmentData['expectedReturnDate'],
                              assignmentRemarks:
                              assignmentData['assignmentRemarks'],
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