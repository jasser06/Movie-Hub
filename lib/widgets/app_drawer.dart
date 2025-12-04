// app_drawer.dart
// Navigation drawer widget
// Provides access to Profile, Settings, and About screens
// Used in HomeScreen

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/routes.dart';
import '../utils/admin_helper.dart';

/// AppDrawer widget
/// Side navigation drawer with app menu
///
/// Features:
/// - User info header
/// - Navigation to Profile, Settings, About
/// - Drawer items with icons
class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Drawer(
      child: Column(
        children: [
          // Drawer header with user info
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            accountName: Text(
              authProvider.displayName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            accountEmail: Text(authProvider.userEmail),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                size: 40,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),

          // Navigation items
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              AppRoutes.navigateTo(context, AppRoutes.profile);
            },
          ),

          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              AppRoutes.navigateTo(context, AppRoutes.settings);
            },
          ),

          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              AppRoutes.navigateTo(context, AppRoutes.about);
            },
          ),

          // Admin panel (only visible to admins)
          if (AdminHelper.isCurrentUserAdmin(authProvider)) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings,
                  color: Color(0xFFE50914)),
              title: const Text(
                'Admin Dashboard',
                style: TextStyle(
                  color: Color(0xFFE50914),
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pop(context); // Close drawer
                AppRoutes.navigateTo(context, AppRoutes.adminDashboard);
              },
            ),
          ],

          const Divider(),

          // Quick stats
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MovieHub',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your movie discovery platform',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
