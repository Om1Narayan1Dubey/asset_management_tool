import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../modules/asset_model.dart';
import '../../../services/providers.dart';

class LocationInfoTab extends ConsumerStatefulWidget {
  final AssetMaster? existingAsset;
  const LocationInfoTab({super.key, this.existingAsset});

  @override
  ConsumerState<LocationInfoTab> createState() => LocationInfoTabState();
}

class LocationInfoTabState extends ConsumerState<LocationInfoTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  String? _selectedLocation;
  String? _selectedDepartment;

  @override
  void initState() {
    super.initState();

    if (widget.existingAsset != null) {
      final e = widget.existingAsset!;
      _selectedLocation = e.location.isEmpty ? null : e.location;
      _selectedDepartment = e.department.isEmpty ? null : e.department;
    }
  }

  
  Map<String, dynamic> getLocationInfoData() {
    return {
      'location': _selectedLocation ?? '',
      'department': _selectedDepartment ?? '',
    };
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final locationsAsync = ref.watch(locationsStreamProvider);
    final departmentsAsync = ref.watch(departmentsStreamProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Deployment Details',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          
          locationsAsync.when(
            loading: () => const CircularProgressIndicator(color: Colors.white),
            error: (e, s) => Text('Error loading locations', style: const TextStyle(color: Colors.red)),
            data: (snapshot) {
              return DropdownButtonFormField<String>(
                value: _selectedLocation,
                dropdownColor: const Color(0xFF1E3A8A),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Assigned Location',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white54)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                ),
                items: snapshot.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = data['name'] as String? ?? 'Unnamed';
                  return DropdownMenuItem(value: name, child: Text(name));
                }).toList(),
                onChanged: (value) => setState(() => _selectedLocation = value),
              );
            },
          ),
          const SizedBox(height: 16),

          
          departmentsAsync.when(
            loading: () => const CircularProgressIndicator(color: Colors.white),
            error: (e, s) => Text('Error loading departments', style: const TextStyle(color: Colors.red)),
            data: (snapshot) {
              return DropdownButtonFormField<String>(
                value: _selectedDepartment,
                dropdownColor: const Color(0xFF1E3A8A),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Assigned Department',
                  labelStyle: TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white54)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
                ),
                items: snapshot.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = data['name'] as String? ?? 'Unnamed';
                  return DropdownMenuItem(value: name, child: Text(name));
                }).toList(),
                onChanged: (value) => setState(() => _selectedDepartment = value),
              );
            },
          ),
        ],
      ),
    );
  }
}