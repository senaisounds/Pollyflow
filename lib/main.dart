import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/hive_service.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'screens/main_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/onboarding_screen.dart';
import 'widgets/custom_error_widget.dart';
import 'widgets/brand_logo.dart';
import 'services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart'; 

import 'services/error_service.dart';
import 'theme/ambient_glass_mood.dart';
import 'theme/liquid_glass_tokens.dart';

void main() async {
  // Capture global synchronous errors
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    // Initialize Notification Service
    final notificationService = NotificationService();
    await notificationService.init();

    // Initialize Firebase
    bool isFirebaseConfigured = false;
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      isFirebaseConfigured = true;

      // Initialize Crashlytics
      if (kReleaseMode) {
        FlutterError.onError = (details) {
          FirebaseCrashlytics.instance.recordFlutterFatalError(details);
        };
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      } else {
        FlutterError.onError = (FlutterErrorDetails details) {
          FlutterError.presentError(details);
          ErrorService.handle(details.exception, context: 'FlutterError', stackTrace: details.stack);
        };
      }
    } catch (e) {
      debugPrint("Firebase not configured yet: $e");
    }

    // Set custom error widget for build errors
    ErrorWidget.builder = (FlutterErrorDetails details) {
      return CustomErrorWidget(
        errorDetails: details,
        onRetry: () {
          // In a real app, you might use a Phoenix-like package to restart
          // or navigate back to the main wrapper
        },
      );
    };

    // Initialize Hive
    bool isHiveInitialized = false;
    try {
      await HiveService.init();
      isHiveInitialized = true;
    } catch (e, stack) {
      debugPrint('Failed to initialize local storage: $e');
      ErrorService.handle(e, context: 'HiveInit', stackTrace: stack);
    }

    if (!isHiveInitialized) {
      runApp(const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Failed to initialize local storage.\nPlease restart the app.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
          ),
          backgroundColor: Color(0xFF121212),
        ),
      ));
      return;
    }

    runApp(BubbleApp(isFirebaseConfigured: isFirebaseConfigured));
  }, (error, stack) {
    // Catch async errors from the zone
    debugPrint('Caught by runZonedGuarded: $error');
    if (kReleaseMode) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    ErrorService.handle(error, context: 'AsyncZone', stackTrace: stack);
  });
}

class BubbleApp extends StatelessWidget {
  final bool isFirebaseConfigured;
  const BubbleApp({super.key, required this.isFirebaseConfigured});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => HiveService()),
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => FirestoreService()),
        Provider(create: (_) => NotificationService()),
        if (isFirebaseConfigured)
          StreamProvider<User?>(
            create: (context) => Provider.of<AuthService>(context, listen: false).authStateChanges,
            initialData: null,
          )
        else
          Provider<User?>(create: (_) => null), // Mock "no user" if no Firebase
      ],
      builder: (context, _) {
        final hiveService = Provider.of<HiveService>(context);
        
        return ValueListenableBuilder(
          valueListenable: hiveService.settingsBox.listenable(),
          builder: (context, box, _) {
            final settings = hiveService.settings;
            final useDyslexicFont = settings.useOpenDyslexic;
            final mood = AmbientGlassMood.fromStorage(settings.ambientMoodId);
            AmbientGlass.apply(mood);

            final baseDarkTheme = ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF0A0B0D),
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: mood.accent,
                brightness: Brightness.dark,
                secondary: mood.accent,
                surface: const Color(0xFF12141A),
              ),
              navigationBarTheme: NavigationBarThemeData(
                backgroundColor: const Color(0xFF1A1D26).withValues(alpha: 0.85),
                indicatorColor: mood.accent.withValues(alpha: 0.22),
              ),
            );

            final baseLightTheme = ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            );

            return MaterialApp(
              scaffoldMessengerKey: ErrorService.scaffoldMessengerKey,
              title: 'Bubble',
              debugShowCheckedModeBanner: false,
              themeMode: ThemeMode.dark,
              // On web, skip Google Fonts network fetch on first paint — system
              // Material fonts are instant; native keeps Poppins/Lexend.
              darkTheme: baseDarkTheme.copyWith(
                textTheme: useDyslexicFont
                    ? (kIsWeb
                        ? baseDarkTheme.textTheme
                        : GoogleFonts.lexendTextTheme(baseDarkTheme.textTheme))
                    : (kIsWeb
                        ? baseDarkTheme.textTheme
                        : GoogleFonts.poppinsTextTheme(baseDarkTheme.textTheme)),
              ),
              theme: baseLightTheme.copyWith(
                textTheme: useDyslexicFont
                    ? (kIsWeb
                        ? baseLightTheme.textTheme
                        : GoogleFonts.lexendTextTheme(baseLightTheme.textTheme))
                    : (kIsWeb
                        ? baseLightTheme.textTheme
                        : GoogleFonts.poppinsTextTheme(baseLightTheme.textTheme)),
              ),
              home: AuthWrapper(isFirebaseConfigured: isFirebaseConfigured),
            );
          },
        );
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  final bool isFirebaseConfigured;
  const AuthWrapper({super.key, required this.isFirebaseConfigured});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isSyncing = false;
  String? _lastUserId;

  @override
  void initState() {
    super.initState();
    if (widget.isFirebaseConfigured) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkSync());
    }
  }

  @override
  Widget build(BuildContext context) {
    // If Firebase isn't configured, bypass auth and go straight to the main screen or onboarding
    if (!widget.isFirebaseConfigured) {
      return _getMainOrOnboarding();
    }

    final user = Provider.of<User?>(context);
    if (user != null) {
      if (_lastUserId != user.uid) {
        _lastUserId = user.uid;
        WidgetsBinding.instance.addPostFrameCallback((_) => _checkSync());
      }
      
      if (_isSyncing) {
        return Scaffold(
          backgroundColor: LiquidGlassTokens.voidBlack,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const BrandLogo(size: 60, showText: false),
                const SizedBox(height: 24),
                CircularProgressIndicator(color: LiquidGlassTokens.accent),
                const SizedBox(height: 16),
                Text(
                  'Syncing with Cloud...',
                  style: LiquidGlassTokens.caption(color: Colors.white54),
                ),
              ],
            ),
          ),
        );
      }
      return _getMainOrOnboarding();
    }
    return const AuthScreen();
  }

  Widget _getMainOrOnboarding() {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    if (!hiveService.settings.hasSeenOnboarding) {
      return const OnboardingScreen();
    }
    return const MainScreen();
  }

  void _checkSync() async {
    if (!mounted || !widget.isFirebaseConfigured) return;
    final user = Provider.of<User?>(context, listen: false);
    if (user != null && !_isSyncing) {
      setState(() => _isSyncing = true);
      try {
        final hiveService = Provider.of<HiveService>(context, listen: false);
        await hiveService.syncFromCloud();
      } catch (e) {
        debugPrint('Sync Error: $e');
      } finally {
        if (mounted) setState(() => _isSyncing = false);
      }
    }
  }
}
