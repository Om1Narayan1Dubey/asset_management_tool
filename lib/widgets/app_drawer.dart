import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modules/parent_category_model.dart';
import '../services/providers.dart';
import '../screens/parent_category_screen.dart';
import '../screens/sub_category_screen.dart';
import '../screens/location_master_screen.dart';
import '../screens/department_screen.dart';
import '../screens/asset_manager_screen.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parentsAsync = ref.watch(parentCategoriesStreamProvider);
    final email = ref.watch(firebaseAuthProvider).currentUser?.email ?? 'Admin';

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 24,
              20,
              20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1E3A8A), Color(0xFF60A5FA)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.business_center,
                  size: 44,
                  color: Colors.white,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Asset Management',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.dashboard),
                  title: const Text('Dashboard'),

                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                  leading: const Icon(Icons.grid_view),
                  title: const Text('All Categories'),
                  onTap: () {
                    final nav = Navigator.of(context);
                    nav.pop();
                    nav.push(
                      MaterialPageRoute(
                        builder: (_) => const ParentCategoryScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.location_on),
                  title: const Text('Locations'),
                  onTap: () {
                    final nav = Navigator.of(context);
                    nav.pop();
                    nav.push(
                      MaterialPageRoute(
                        builder: (_) => const LocationMasterScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.business),
                  title: const Text('Departments'),
                  onTap: () {
                    final nav = Navigator.of(context);
                    nav.pop();
                    nav.push(
                      MaterialPageRoute(
                        builder: (_) => const DepartmentScreen(),
                      ),
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons.inventory,
                    color: Colors.blueAccent,
                  ),

                  title: const Text('Asset Manager'),

                  onTap: () {
                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AssetManagerScreen(),
                      ),
                    );
                  },
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    'CATEGORIES',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: Colors.grey,
                    ),
                  ),
                ),

                ...parentsAsync.when<List<Widget>>(
                  loading: () => [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: LinearProgressIndicator(),
                    ),
                  ],
                  error: (e, s) => [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Error: $e'),
                    ),
                  ],
                  data: (snapshot) {
                    if (snapshot.docs.isEmpty) {
                      return [
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No categories yet'),
                        ),
                      ];
                    }
                    return snapshot.docs.map((doc) {
                      final parent = ParentCategory.fromFirestore(
                        doc.id,
                        doc.data() as Map<String, dynamic>,
                      );
                      return ListTile(
                        leading: const Icon(
                          Icons.folder,
                          color: Color(0xFF1E3A8A),
                        ),
                        title: Text(parent.name),
                        subtitle: Text(parent.code),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          final nav = Navigator.of(context);
                          nav.pop();
                          nav.push(
                            MaterialPageRoute(
                              builder: (_) => SubCategoryScreen(parent: parent),
                            ),
                          );
                        },
                      );
                    }).toList();
                  },
                ),
              ],
            ),
          ),

          const Divider(height: 1),
          SafeArea(
            top: false,
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () async {
                final nav = Navigator.of(context);
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Logout?'),
                    content: const Text('You will need to sign in again.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  nav.popUntil((route) => route.isFirst);
                  await ref.read(firebaseAuthProvider).signOut();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
