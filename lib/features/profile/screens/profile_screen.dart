import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:my_fundi/features/auth/providers/auth_provider.dart';
import 'package:my_fundi/core/theme/app_theme.dart';
import 'package:my_fundi/core/providers/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userModel = authProvider.userModel;

    if (userModel == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Settings if needed
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Avatar
            const CircleAvatar(
              radius: 50,
              backgroundColor: AppTheme.accentGreen,
              child: Icon(Icons.person, size: 50, color: AppTheme.lightText),
              // TODO: Load user image if available
            ),
            const SizedBox(height: 16),

            // Name & Email
            Text(
              userModel.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.lightText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              userModel.email,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.secondaryDark,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.accentGreen),
              ),
              child: Text(
                userModel.role.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.accentGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Menu Options
            ListTile(
              leading: Icon(
                Icons.brightness_6,
                color: Theme.of(context).iconTheme.color,
              ),
              title: Text(
                'Dark Mode',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              trailing: Switch(
                value: context.watch<ThemeProvider>().isDarkMode,
                onChanged: (val) =>
                    context.read<ThemeProvider>().toggleTheme(val),
                activeColor: AppTheme.accentGreen,
              ),
            ),
            const Divider(color: Colors.black12),

            ListTile(
              leading: Icon(Icons.favorite, color: Colors.redAccent),
              title: Text(
                'Saved Fundis',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey,
              ),
              onTap: () => context.push('/profile/saved'),
            ),
            const Divider(color: Colors.black12),

            ListTile(
              leading: Icon(
                Icons.edit,
                color: Theme.of(context).iconTheme.color,
              ),
              title: Text(
                'Edit Personal Info',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey,
              ),
              onTap: () => context.push('/profile/edit'),
            ),
            const Divider(color: Colors.black12),

            if (userModel.isFundi) ...[
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.work, color: AppTheme.lightText),
                title: const Text(
                  'Edit Fundi Profile',
                  style: TextStyle(color: AppTheme.lightText),
                ),
                subtitle: const Text(
                  'Manage skills, portfolio, and saved details',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
                onTap: () => context.push('/fundi-profile/edit'),
              ),
              const Divider(color: Colors.white10),
            ],

            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Sign Out',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppTheme.secondaryDark,
                    title: const Text(
                      'Sign Out?',
                      style: TextStyle(color: AppTheme.lightText),
                    ),
                    content: const Text(
                      'Are you sure you want to sign out?',
                      style: TextStyle(color: AppTheme.lightText),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text(
                          'Sign Out',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );

                if (confirm == true) {
                  await context.read<AuthProvider>().signOut();
                  // Router should handle redirect based on auth state
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
