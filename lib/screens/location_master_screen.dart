import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modules/location_model.dart';
import '../services/providers.dart';
import '../services/firestore_service.dart';
import '../widgets/location/location_card.dart';
import '../widgets/location/add_location_form.dart';
import '../widgets/decoration/decorative_background.dart';

class LocationMasterScreen extends ConsumerWidget {
  const LocationMasterScreen({super.key});

  void _openForm(BuildContext context, {AssetLocation? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AddLocationForm(existing: existing),
    );
  }

  Future<void> _confirmDelete(BuildContext context, AssetLocation loc) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Location?'),
        content: Text('Are you sure you want to delete "${loc.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirestoreService().deleteLocation(loc.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(locationsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Master'),
        elevation: 0,
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
      ),
      body: DecorativeBackground(
        child: locationsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
          error: (err, stack) => Center(
            child: Text(
              'Error: $err',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          data: (snapshot) {
            if (snapshot.docs.isEmpty) {
              return const Center(
                child: Text(
                  'No locations yet.\nTap + to add one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: snapshot.docs.length,
              itemBuilder: (context, index) {
                final doc = snapshot.docs[index];
                final loc = AssetLocation.fromFirestore(
                  doc.id,
                  doc.data() as Map<String, dynamic>,
                );

                return LocationCard(
                  location: loc,
                  onEdit: () => _openForm(context, existing: loc),
                  onDelete: () => _confirmDelete(context, loc),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Color(0xFF1E3A8A)),
        onPressed: () => _openForm(context),
      ),
    );
  }
}
