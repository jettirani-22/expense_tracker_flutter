import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/theme_provider.dart';
import 'services/expense_storage_service.dart';
import 'screens/auth/auth_gate.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase with safe diagnostics (no secret exposure)
  if (SupabaseConfig.isConfigured) {
    try {
      final diag = SupabaseConfig.getDiagnosticStatus();
      debugPrint('[Supabase] Initializing: source=${diag['source']}, urlSchemeValid=${diag['urlSchemeValid']}, keyLength=${diag['keyLength']}, prefix=${diag['keyPrefix']}');

      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        publishableKey: SupabaseConfig.supabasePublishableKey,
      );
      debugPrint('[Supabase] Successfully initialized client');
    } catch (e) {
      debugPrint('[Supabase] Initialization error: $e');
    }
  } else {
    debugPrint(
      '[Supabase] Warning: Missing or invalid credentials. Diagnostic: ${SupabaseConfig.getDiagnosticStatus()}',
    );
  }

  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<NotificationProvider, ExpenseProvider>(
          create: (ctx) => ExpenseProvider(ExpenseStorageService())..loadExpenses(),
          update: (ctx, notif, expense) {
            expense!.attachNotificationProvider(notif);
            return expense;
          },
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'ExpenseTracker+',
            debugShowCheckedModeBanner: false,
            themeMode: theme.themeMode,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.light,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primaryPurple,
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: AppColors.backgroundLight,
              cardColor: AppColors.cardSurfaceLight,
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primaryPurple,
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: AppColors.backgroundDark,
              cardColor: AppColors.cardSurfaceDark,
            ),
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
