import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:window_manager/window_manager.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/app_layout.dart';
import 'core/database/db_helper.dart';

import 'features/dashboard/presentation/views/dashboard_view.dart';
import 'features/applicants/presentation/views/applicants_list_view.dart';
import 'features/applicants/presentation/views/applicant_form_view.dart';
import 'features/settings/presentation/views/settings_view.dart';
import 'features/settings/presentation/providers/settings_provider.dart';
import 'features/dashboard/presentation/views/lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize window manager for clean desktop UI sizing
  await windowManager.ensureInitialized();
  
  // Set custom size for Foreign Agency Desktop layout
  WindowOptions windowOptions = const WindowOptions(
    size: Size(1280, 850),
    minimumSize: Size(1024, 768),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    title: 'Belqora Foreign Agency - CV Generator',
  );
  
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // Force Database check before boot
  await DbHelper.database;

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}



class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final isUnlocked = ref.watch(appUnlockedProvider);

    final router = GoRouter(
      initialLocation: isUnlocked ? '/' : '/lock',
      redirect: (context, state) {
        if (!isUnlocked && state.matchedLocation != '/lock') {
          return '/lock';
        }
        if (isUnlocked && state.matchedLocation == '/lock') {
          return '/';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/lock',
          builder: (context, state) => const LockScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) {
            return AppLayout(child: child);
          },
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const DashboardView(),
            ),
            GoRoute(
              path: '/applicants',
              builder: (context, state) => const ApplicantsListView(),
            ),
            GoRoute(
              path: '/applicants/new',
              builder: (context, state) => const ApplicantFormView(),
            ),
            GoRoute(
              path: '/applicants/edit/:id',
              builder: (context, state) {
                final id = state.pathParameters['id'];
                return ApplicantFormView(id: id);
              },
            ),
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsView(),
            ),
          ],
        ),
      ],
    );

    return settingsAsync.when(
      data: (settings) {
        final isDarkMode = settings.theme == 'dark';
        
        return MaterialApp.router(
          title: 'CV Generator',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
          routerConfig: router,
        );
      },
      loading: () => const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (err, st) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Initialization Error: $err'),
          ),
        ),
      ),
    );
  }
}
