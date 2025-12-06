import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/extensions.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProfileHeader(context),
            const SizedBox(height: 24),
            _buildStatsRow(context),
            const SizedBox(height: 24),
            _buildMenuSection(context, 'Account', [
              _MenuItem(Icons.person_outline, 'Edit Profile', () {}),
              _MenuItem(Icons.workspace_premium_outlined, 'Subscription', () {}),
              _MenuItem(Icons.payment, 'Payment Methods', () {}),
            ]),
            const SizedBox(height: 16),
            _buildMenuSection(context, 'Preferences', [
              _MenuItem(Icons.palette_outlined, 'Theme', () {}),
              _MenuItem(Icons.straighten, 'Measurement Units', () {}),
              _MenuItem(Icons.notifications_outlined, 'Notifications', () => context.push('/notifications')),
            ]),
            const SizedBox(height: 16),
            _buildMenuSection(context, 'Support', [
              _MenuItem(Icons.help_outline, 'Help Center', () {}),
              _MenuItem(Icons.info_outline, 'About', () {}),
              _MenuItem(Icons.logout, 'Sign Out', () => _signOut(context), isDestructive: true),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: AppColors.primary,
          child: const Text('JD', style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 16),
        Text('John Doe', style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('john.doe@example.com', style: context.textTheme.bodyMedium?.copyWith(color: AppColors.grey500)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
          child: Text('Pro Member', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStat(context, '12', 'Scans'),
        Container(width: 1, height: 40, color: AppColors.grey300),
        _buildStat(context, '8', 'Projects'),
        Container(width: 1, height: 40, color: AppColors.grey300),
        _buildStat(context, '\$2.4k', 'Saved'),
      ],
    );
  }

  Widget _buildStat(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(value, style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: context.textTheme.bodySmall?.copyWith(color: AppColors.grey500)),
      ],
    );
  }

  Widget _buildMenuSection(BuildContext context, String title, List<_MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.textTheme.titleSmall?.copyWith(color: AppColors.grey500)),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: items.map((item) => ListTile(
              leading: Icon(item.icon, color: item.isDestructive ? AppColors.error : null),
              title: Text(item.label, style: TextStyle(color: item.isDestructive ? AppColors.error : null)),
              trailing: const Icon(Icons.chevron_right),
              onTap: item.onTap,
            )).toList(),
          ),
        ),
      ],
    );
  }

  void _signOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(const AuthSignOutRequested());
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  _MenuItem(this.icon, this.label, this.onTap, {this.isDestructive = false});
}
