import 'package:flutter/material.dart';
import '../widgets/decoration/decorative_background.dart';
import 'add_asset_screen.dart';

class AssetManagerScreen extends StatelessWidget {
  const AssetManagerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asset Manager'),
        elevation: 0,
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
      ),

      body: DecorativeBackground(
        child: const Center(
          child: Text(
            'No asset found , use "+" to add new asset',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Color(0xFF1E3A8A)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddAssetScreen()),
          );
        },
      ),
    );
  }
}
