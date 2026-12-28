import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:muslim_core/muslim_core.dart';
import 'package:rabbaanii_portal/di/providers.dart';
import 'package:rabbaanii_portal/generated/l10n.dart';
import 'package:rabbaanii_portal/models/muslim/walsan_prayer_time_source.dart';
import 'package:rabbaanii_portal/presentation/ibadah/muslim_providers.dart';
import 'package:rabbaanii_portal/res/flavor_config.dart';
import 'package:rabbaanii_portal/res/strings.dart';
import 'package:rabbaanii_portal/routing/app_router.dart';

class MyApp extends HookConsumerWidget {
  final AdaptiveThemeMode? adaptiveThemeMode;

  const MyApp({super.key, this.adaptiveThemeMode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(goRouterProvider);
    useEffect(() {
      setupInteractedMessage(ref);
      return null;
    }, []);

    final muslimCoreConfig = useMemoized(
      () => MuslimCoreConfig(
        enabledMenus: const <MuslimMenu>{
          MuslimMenu.quran,
          MuslimMenu.hadith,
          MuslimMenu.prayerTime,
          MuslimMenu.qibla,
          MuslimMenu.dhikrMorning,
          MuslimMenu.dhikrEvening,
          MuslimMenu.murottal,
        },
        prayerTimeSource: WalsanPrayerTimeSource(ref.watch(dioProvider)),
        locationProvider: WalsanLocationProvider(
          () => ref.read(getCurrentLocationProvider.future),
        ),
        compassProvider: const WalsanCompassProvider(),
      ),
      [],
    );

    return MuslimCoreScope(
      config: muslimCoreConfig,
      child: AdaptiveTheme(
        light: FlexThemeData.light(
          useMaterial3: true,
          scheme: FlexScheme.greenM3,
          transparentStatusBar: true,
        ),
        dark: FlexThemeData.dark(
          useMaterial3: true,
          scheme: FlexScheme.greenM3,
          transparentStatusBar: true,
        ),
        initial: adaptiveThemeMode ?? AdaptiveThemeMode.light,
        builder: (light, dark) => MaterialApp.router(
          title: AppConstant.appName,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.supportedLocales,
          routerConfig: goRouter,
          theme: light,
          darkTheme: dark,
          debugShowCheckedModeBanner: kDebugMode,
          builder: (context, child) {
            final appChild = child ?? const SizedBox.shrink();
            // Banner environment: LOCAL (dev) dan STAGING (server uji).
            // Build release tidak bisa memakai banner debug bawaan Flutter
            // (CheckedModeBanner hanya hidup di mode debug), jadi banner
            // digambar sendiri dengan tampilan yang sama (22 Nov 2026).
            if (FlavorConfig.isLocal) {
              return Banner(
                message: 'LOCAL',
                location: BannerLocation.topEnd,
                color: Colors.red,
                child: appChild,
              );
            }
            if (FlavorConfig.isStaging) {
              return Banner(
                message: 'STAGING',
                location: BannerLocation.topEnd,
                color: const Color(0xFFFFC107),
                textStyle: const TextStyle(
                  color: Color(0xFF000000),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                child: appChild,
              );
            }
            return appChild;
          },
        ),
      ),
    );
  }

  // It is assumed that all messages contain a data field with the key 'type'
  Future<void> setupInteractedMessage(WidgetRef ref) async {
    // Firebase is not initialized on web (see main.dart), so
    // FirebaseMessaging.instance would throw here.
    if (kIsWeb) return;

    // Get any messages which caused the application to open from
    // a terminated state.
    RemoteMessage? initialMessage =
        await ref.watch(firebaseMessagingProvider).getInitialMessage();
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel', // id
      'High Importance Notifications', // title
      description:
          'This channel is used for important notifications.', // description
      importance: Importance.max,
    );

    final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    // If the message also contains a data property with a "type" of "chat",
    // navigate to a chat screen
    if (initialMessage != null) {
      _handleMessage(initialMessage, channel, flutterLocalNotificationsPlugin);
    }

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessageOpenedApp.listen(
      (event) {
        _handleMessage(event, channel, flutterLocalNotificationsPlugin);
      },
    );
  }

  void _handleMessage(
    RemoteMessage message,
    AndroidNotificationChannel channel,
    FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
  ) {
    // if (message.data['type'] == 'chat') {
    //   Navigator.pushNamed(context, '/chat',
    //     arguments: ChatArguments(message),
    //   );
    // }
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;
    // If `onMessage` is triggered with a notification, construct our own
    // local notification to show to users using the created channel.
    if (notification != null && android != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            icon: android.smallIcon,
          ),
        ),
      );
    }
  }
}
