import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (!auth.isLoggedIn) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.person_outline, size: 80, color: AppColors.textLight),
              const SizedBox(height: 16),
              const Text('Sign in to view profile', style: TextStyle(fontSize: 18, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => Navigator.pushNamed(context, '/login'), child: const Text('Sign In')),
            ]));
          }
          final user = auth.userModel;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    (user?.name.isNotEmpty == true ? user!.name[0] : user?.email.isNotEmpty == true ? user!.email[0] : 'U').toUpperCase(),
                    style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),
                Text(user?.name ?? 'User', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(user?.email ?? '', style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 32),

                _menuItem(Icons.receipt_long, 'My Orders', () => Navigator.pushNamed(context, '/orders')),
                _menuItem(Icons.favorite, 'Wishlist', () => Navigator.pushNamed(context, '/wishlist')),
                _menuItem(Icons.info, 'About Us', () => Navigator.pushNamed(context, '/about')),
                _menuItem(Icons.contact_mail, 'Contact Us', () => Navigator.pushNamed(context, '/contact')),
                if (auth.isAdmin)
                  _menuItem(Icons.admin_panel_settings, 'Admin Portal', () => Navigator.pushNamed(context, '/admin/dashboard')),
                const SizedBox(height: 16),
                _menuItem(Icons.logout, 'Logout', () {
                  auth.signOut();
                  Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                }, color: AppColors.error),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color ?? AppColors.primary),
        title: Text(title, style: TextStyle(color: color)),
        trailing: Icon(Icons.chevron_right, color: color ?? AppColors.textLight),
        onTap: onTap,
      ),
    );
  }
}
