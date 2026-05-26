import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'firebase_options.dart';
import 'features/auth/presentation/providers/session_sync_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment configurations dynamically
  const String environment = String.fromEnvironment('ENV', defaultValue: 'dev');
  final String envFileName = environment == 'prod' ? '.env.prod' : '.env.dev';

  try {
    await dotenv.load(fileName: envFileName);
  } catch (e) {
    debugPrint('Warning: Could not load environment file $envFileName: $e');
    // Fallback to standard .env if available
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      debugPrint('Warning: Default .env file also not found. Running with empty environment.');
    }
  }

  // Initialize Firebase using the configuration loaded into dotenv
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Setup Firebase Crashlytics
    if (kDebugMode) {
      // Force disable Crashlytics collection in debug mode
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    } else {
      // Enable collection and hooks for release builds
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
      
      // Pass all uncaught "fatal" errors from the framework to Crashlytics
      FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

      // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }
  } catch (e) {
    debugPrint('Critical Error: Failed to initialize Firebase/Crashlytics: $e');
  }

  // Initialize date formatting for Russian locale
  await initializeDateFormatting('ru_RU', null);

  runApp(
    const ProviderScope(
      child: PackMateApp(),
    ),
  );
}

class PackMateApp extends ConsumerWidget {
  const PackMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Initialize session sync controller - it will auto-sync on auth state changes
    ref.watch(sessionSyncControllerProvider);

    // Enable auto-sync of local changes to Firestore
    ref.watch(autoSyncProvider);

    return MaterialApp.router(
      title: 'PackMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
