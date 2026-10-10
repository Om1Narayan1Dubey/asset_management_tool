import 'package:flutter/material.dart';
import '../../../modules/asset_model.dart';

class AssetStatusTab extends StatefulWidget {
  final AssetMaster? existingAsset;
  const AssetStatusTab({super.key, this.existingAsset});

  @override
  State<AssetStatusTab> createState() => AssetStatusTabState();
}

class AssetStatusTabState extends State<AssetStatusTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  static const List<String> _statusOptions = [
    'Available',
    'Assigned',
    'In Use',
    'Under Maintenance',
    'Damaged',
    'Lost',
    'Stolen',
    'Retired',
    'Disposed',
  ];

  String _selectedStatus = 'Available';
  final _remarksController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existingAsset != null) {
      final e = widget.existingAsset!;
      _selectedStatus = e.status.isEmpty ? 'Available' : e.status;
      _remarksController.text = e.statusRemarks;
    }
  }

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  Map<String, dynamic> getAssetStatusData() {
    return {
      'status': _selectedStatus,
      'statusRemarks': _remarksController.text.trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Condition',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: _selectedStatus,
            dropdownColor: const Color(0xFF1E3A8A),
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Asset Status',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
            items: _statusOptions
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _selectedStatus = value);
            },
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _remarksController,
            style: const TextStyle(color: Colors.white),
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Status Remarks (optional)',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white54),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
