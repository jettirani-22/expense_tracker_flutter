import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';

/// Top Navigation Header with Search bar, Notification Dropdown, Theme Switch, and User Profile.
class DashboardHeader extends StatelessWidget {
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;

  const DashboardHeader({
    super.key,
    this.searchController,
    this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final notifProvider = context.watch<NotificationProvider>();
    final isDark = themeProvider.isDarkMode;
    final displayName = auth.displayName;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      child: Row(
        children: [
          // Search Bar
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.cardSurfaceColor(isDark),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorderColor(isDark), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cardShadowColor(isDark),
                    offset: const Offset(0, 4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                style: TextStyle(color: AppColors.textHeadingColor(isDark)),
                decoration: InputDecoration(
                  hintText: 'Search transactions, categories...',
                  hintStyle: TextStyle(
                    color: AppColors.textMutedColor(isDark),
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AppColors.textMutedColor(isDark),
                  ),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Center(
                      widthFactor: 1,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundColor(isDark),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorderColor(isDark)),
                        ),
                        child: Text(
                          'Ctrl + K',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMutedColor(isDark),
                          ),
                        ),
                      ),
                    ),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),

          // Notification Bell with Dropdown Menu
          _buildNotificationBell(context, notifProvider, isDark),
          const SizedBox(width: 14),

          // Theme Toggle Pill (Interactive Switch)
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => themeProvider.toggleTheme(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.cardSurfaceColor(isDark),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorderColor(isDark)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cardShadowColor(isDark),
                      offset: const Offset(0, 4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      size: 18,
                      color: isDark ? const Color(0xFFC7B9FA) : const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 32,
                      height: 18,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF4B2DBF) : AppColors.primaryPurple,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: isDark ? Alignment.centerRight : Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // User Profile Menu & Logout
          PopupMenuButton<String>(
            tooltip: 'Profile Menu',
            onSelected: (val) async {
              if (val == 'logout') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Log out'),
                    content: const Text('Are you sure you want to log out?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Log Out'),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  await context.read<AuthProvider>().signOut();
                }
              }
            },
            offset: const Offset(0, 52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            color: AppColors.cardSurfaceColor(isDark),
            itemBuilder: (ctx) => [
              PopupMenuItem(
                enabled: false,
                child: Text(
                  'Signed in as\n$displayName',
                  style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textHeadingColor(isDark)),
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: const [
                    Icon(Icons.logout, size: 18, color: Colors.red),
                    SizedBox(width: 10),
                    Text('Log Out', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: AppColors.cardSurfaceColor(isDark),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorderColor(isDark)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cardShadowColor(isDark),
                    offset: const Offset(0, 4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: isDark ? const Color(0xFF381A94) : const Color(0xFFDDD8F5),
                    child: Text(
                      displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textHeadingColor(isDark),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppColors.textMutedColor(isDark),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationBell(BuildContext context, NotificationProvider notifProvider, bool isDark) {
    return PopupMenuButton<String>(
      tooltip: 'Notifications',
      offset: const Offset(0, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: AppColors.cardSurfaceColor(isDark),
      itemBuilder: (ctx) {
        final items = notifProvider.notifications;
        if (items.isEmpty) {
          return [
            PopupMenuItem(
              enabled: false,
              child: SizedBox(
                width: 320,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2B2050) : const Color(0xFFF2EEFF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.notifications_off_outlined, color: AppColors.primaryPurple, size: 28),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "You're all caught up!",
                        style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textHeadingColor(isDark)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'No recent alerts or budget warnings.',
                        style: TextStyle(fontSize: 12, color: AppColors.textMutedColor(isDark)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ];
        }

        return [
          PopupMenuItem(
            enabled: false,
            child: SizedBox(
              width: 340,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Notifications',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.textHeadingColor(isDark),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      notifProvider.markAllAsRead();
                    },
                    child: const Text('Mark all as read', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
          ),
          const PopupMenuDivider(),
          ...items.take(5).map((n) {
            return PopupMenuItem(
              enabled: false,
              child: SizedBox(
                width: 340,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _notifColor(n.type).withAlpha(30),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(_notifIcon(n.type), size: 18, color: _notifColor(n.type)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppColors.textHeadingColor(isDark),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              n.message,
                              style: TextStyle(fontSize: 12, color: AppColors.textMutedColor(isDark)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const PopupMenuDivider(),
          PopupMenuItem(
            onTap: notifProvider.clearAll,
            child: Center(
              child: Text(
                'Clear all notifications',
                style: TextStyle(color: Colors.red.shade400, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ];
      },
      child: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          color: AppColors.cardSurfaceColor(isDark),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorderColor(isDark)),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadowColor(isDark),
              offset: const Offset(0, 4),
              blurRadius: 10,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              notifProvider.hasUnread ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
              size: 20,
              color: notifProvider.hasUnread ? AppColors.primaryPurple : AppColors.textBodyColor(isDark),
            ),
            if (notifProvider.hasUnread)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: AppColors.expenseRose,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                  child: Text(
                    notifProvider.unreadCount > 9 ? '9+' : '${notifProvider.unreadCount}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _notifIcon(NotificationType type) {
    switch (type) {
      case NotificationType.expenseAdded:
        return Icons.add_circle_outline_rounded;
      case NotificationType.expenseDeleted:
        return Icons.delete_outline_rounded;
      case NotificationType.budgetWarning:
        return Icons.warning_amber_rounded;
      case NotificationType.budgetExceeded:
        return Icons.error_outline_rounded;
      case NotificationType.info:
        return Icons.info_outline_rounded;
    }
  }

  Color _notifColor(NotificationType type) {
    switch (type) {
      case NotificationType.expenseAdded:
        return AppColors.incomeGreen;
      case NotificationType.expenseDeleted:
        return Colors.orange;
      case NotificationType.budgetWarning:
        return const Color(0xFFF59E0B);
      case NotificationType.budgetExceeded:
        return AppColors.expenseRose;
      case NotificationType.info:
        return AppColors.primaryPurple;
    }
  }
}
