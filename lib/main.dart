import 'dart:ui';

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_core/muslim_core.dart';
import 'package:rabbaanii_portal/app.dart';
import 'package:rabbaanii_portal/firebase_options.dart';
import 'package:rabbaanii_portal/utils/remembered_session.dart';
import 'package:rabbaanii_portal/utils/shared_preferences_helper.dart';
import 'package:rabbaanii_portal/utils/web_bundle_refresh.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'di/providers.dart';

SharedPreferences? globalPrefs;
final GlobalKey<NavigatorState> globalNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TEMP: Firebase init disabled for debugging Flutter web blank hitam.
  // Skip Firebase on web build (kIsWeb) since DefaultFirebaseOptions web
  // config may not be available in this build environment.
  if (!kIsWeb) {
    await _initFirebase();
  }
  globalPrefs = await SharedPreferences.getInstance();
  final currentTheme = await AdaptiveTheme.getThemeMode();
  final container = await _bootstrap();
  final muslimCoreConfig = await _muatSetelanIslam();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: MyApp(
        adaptiveThemeMode: currentTheme,
        muslimCoreConfig: muslimCoreConfig,
      ),
    ),
  );

  if (kIsWeb) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WebBundleRefresh.ensureFreshBundle();
    });
  }
}

Future<MuslimCoreConfig> _muatSetelanIslam() async {
  try {
    return await MuslimCoreConfig.loadFromAsset('assets/muslim_core.json');
  } catch (error) {
    debugPrint('Setelan Islam gagal dibaca: $error');
    return const MuslimCoreConfig(enabledMenus: <MuslimMenu>{});
  }
}

Future<void> _initFirebase() async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    
    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };
    
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (e) {
    debugPrint('Error initializing Firebase: $e');
  }
}

Future<ProviderContainer> _bootstrap() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    RememberedSession(SharedPreferencesHelper(prefs)).purgeLegacyPassword();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
    );

    return container;
  } catch (e) {
    debugPrint('Error during bootstrap: $e');
    rethrow;
  }
}
