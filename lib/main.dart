import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_text_styles.dart';
import 'core/services/notification_service.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/dashboard/presentation/main_navigation.dart';
import 'features/dashboard/presentation/admin_dashboard_page.dart';
import 'features/tasks/providers/task_provider.dart';
import 'features/production/providers/production_provider.dart';
import 'features/notifications/providers/notification_provider.dart';
import 'features/health/providers/health_provider.dart';

// Global navigator key — digunakan untuk navigasi lintas-context (e.g. setelah logout)
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Notification service
final notificationService = NotificationService();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notification service placeholder
  await notificationService.init();

  // Initialize SharedPreferences
  await SharedPreferences.getInstance();

  // Initialize date formatting for Indonesian locale
  await initializeDateFormatting('id_ID', null);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => ProductionProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => HealthProvider()),
      ],
      child: const BirdFarmApp(),
    ),
  );
}

class BirdFarmApp extends StatefulWidget {
  const BirdFarmApp({super.key});

  @override
  State<BirdFarmApp> createState() => _BirdFarmAppState();
}

class _BirdFarmAppState extends State<BirdFarmApp> {
  bool _isCheckingAuth = true;

  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    final authProvider = context.read<AuthProvider>();

    // Pasang listener: redirect ke LoginPage setiap kali isAuthenticated = false
    authProvider.addListener(() {
      if (!authProvider.isAuthenticated) {
        navigatorKey.currentState?.pushAndRemoveUntil(
          CupertinoPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
        );
      }
    });

    await authProvider.tryAutoLogin();

    if (mounted) {
      setState(() => _isCheckingAuth = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      title: 'Bird Farm MIS',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: CupertinoThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        textTheme: CupertinoTextThemeData(
          textStyle: AppTextStyles.body(),
          navTitleTextStyle: AppTextStyles.headline(
            color: AppColors.label,
          ),
          navLargeTitleTextStyle: AppTextStyles.largeTitle(
            color: AppColors.label,
          ),
        ),
        barBackgroundColor: AppColors.systemBackground.withOpacity(0.9),
        brightness: Brightness.light,
      ),
      home: _isCheckingAuth
          ? const _SplashScreen()
          : Consumer<AuthProvider>(
              builder: (context, auth, _) {
                if (auth.isAuthenticated) {
                  // Role-based navigation
                  // ValueKey ensures widget state is fully reset on each login
                  if (auth.isAdmin) {
                    return AdminDashboardPage(key: ValueKey('admin-${auth.user?.id}'));
                  }
                  return MainNavigation(key: ValueKey('karyawan-${auth.user?.id}'));
                }
                return const LoginPage();
              },
            ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: AppColors.background,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary,
                    AppColors.primaryDark,
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  '🐦',
                  style: TextStyle(fontSize: 48),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Bird Farm MIS',
              style: AppTextStyles.title2(color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              'Memuat aplikasi...',
              style: AppTextStyles.subheadline(color: AppColors.secondaryLabel),
            ),
            const SizedBox(height: 24),
            const CupertinoActivityIndicator(),
          ],
        ),
      ),
    );
  }
}