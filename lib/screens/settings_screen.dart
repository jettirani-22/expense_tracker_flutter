import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final email = auth.currentUser?.email ?? 'No email linked';
    final name = auth.displayName;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Settings & Profile',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textHeading),
        ),
        const SizedBox(height: 6),
        const Text(
          'Manage your user profile and application preferences.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 24),

        // User Profile Card
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.chartPurpleLight,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.sidebarTop),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textHeading)),
                      const SizedBox(height: 4),
                      Text(email, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                      const SizedBox(height: 4),
                      const Text('Currency: Indian Rupee (₹)', style: TextStyle(color: AppColors.chartPurple, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Actions
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.security_rounded, color: AppColors.chartPurple),
                title: const Text('Row Level Security (RLS)'),
                subtitle: const Text('Active — your data is securely isolated by auth.uid()'),
                trailing: const Icon(Icons.check_circle_rounded, color: AppColors.incomeGreen),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.expenseRose),
                title: const Text('Log Out', style: TextStyle(color: AppColors.expenseRose, fontWeight: FontWeight.w600)),
                subtitle: const Text('Terminate your current session'),
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Log Out'),
                      content: const Text('Are you sure you want to log out of ExpenseTracker+?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Log Out')),
                      ],
                    ),
                  );
                  if (ok == true && context.mounted) {
                    await context.read<AuthProvider>().signOut();
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
