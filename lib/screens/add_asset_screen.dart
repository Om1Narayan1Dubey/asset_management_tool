import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../widgets/decoration/decorative_background.dart';

class AddAssetScreen extends StatefulWidget {
  const AddAssetScreen({super.key});

  @override
  State<AddAssetScreen> createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends State<AddAssetScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Add Asset'),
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
                child: const TabBarView(
                  children: [
                    Center(
                      child: Text(
                        'Basic Info Form Goes Here',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    Center(
                      child: Text(
                        'Purchase Info Form Goes Here',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    Center(
                      child: Text(
                        'Location Info Form Goes Here',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    Center(
                      child: Text(
                        'Asset Status Form Goes Here',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    Center(
                      child: Text(
                        'Assignment Info Form Goes Here',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      padding: const EdgeInsets.symmetric(vertical: 16),

                      side: const BorderSide(color: Colors.white24, width: 1),
                    ),
                    onPressed: () {
                      if (kDebugMode) {
                        print('Save and change clicked');
                      }
                    },
                    child: const Text(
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
            ],
          ),
        ),
      ),
    );
  }
}
