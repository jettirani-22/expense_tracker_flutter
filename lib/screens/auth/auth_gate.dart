import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/expense_provider.dart';
import '../../providers/notification_provider.dart';
import '../dashboard_screen.dart';
import 'login_screen.dart';

/// Routes user to DashboardScreen if authenticated, or LoginScreen if not.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _lastUserId;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isAuthenticated) {
          final currentId = auth.currentUser?.id;
          if (currentId != null && currentId != _lastUserId) {
            _lastUserId = currentId;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                // Scope notifications to the logged-in user
                context.read<NotificationProvider>().setUserId(currentId);
                context.read<ExpenseProvider>().loadExpenses();
              }
            });
          }
          return const DashboardScreen();
        }

        // Reset user notifications scope on sign out
        if (_lastUserId != null) {
          _lastUserId = null;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context.read<NotificationProvider>().setUserId(null);
            }
          });
        }
        return const LoginScreen();
      },
    );
  }
}
