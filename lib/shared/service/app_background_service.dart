import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:attendance_management/core/translations/locale_keys.g.dart';
import 'package:attendance_management/routes/app_router.dart';
import 'package:attendance_management/shared/service/ble_service.dart';
import 'package:easy_localization/easy_localization.dart';

// ignore: implementation_imports
import 'package:easy_localization/src/easy_localization_controller.dart';

// ignore: implementation_imports
import 'package:easy_localization/src/localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_android/shared_preferences_android.dart';

Future<void> initBackgroundLocalization([Locale? targetLocale]) async {
  await EasyLocalization.ensureInitialized();

  Locale localeToUse = targetLocale ?? const Locale('en');

  if (targetLocale == null) {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final savedLocale = prefs.getString('locale');
    if (savedLocale != null && savedLocale.isNotEmpty) {
      final parts = savedLocale.split('_');
      localeToUse = parts.length > 1 ? Locale(parts[0], parts[1]) : Locale(parts[0]);
    }
  }

  final controller = EasyLocalizationController(
    saveLocale: true,
    useFallbackTranslations: true,
    useOnlyLangCode: true,
    path: 'assets/translations',
    supportedLocales: const [Locale('en'), Locale('id')],
    fallbackLocale: const Locale('en'),
    startLocale: localeToUse,
    onLoadError: (e) {
      debugPrint('[Background Localization Error] $e');
    },
    assetLoader: const RootBundleAssetLoader(),
  );

  await controller.loadTranslations();

  Localization.load(
    localeToUse,
    translations: controller.translations,
    fallbackTranslations: controller.fallbackTranslations,
  );
}

@pragma('vm:entry-point')
class AppBackgroundService {
  static const String channelId = 'foreground_service_channel';
  static const int bleNotificationId = 111;
  static const int simNotificationId = 222;
  static const int systemNotificationId = 999;

  static Future<void> initializeService() async {
    final service = FlutterBackgroundService();

    final localNotificationPlugin = FlutterLocalNotificationsPlugin();

    const AndroidNotificationChannel notificationChannel = AndroidNotificationChannel(
      channelId,
      "Background Service Monitor",
      description: "Channel to monitor status in the background.",
      importance: Importance.max,
    );

    await localNotificationPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(notificationChannel);

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        isForegroundMode: true,
        notificationChannelId: channelId,
        foregroundServiceNotificationId: systemNotificationId,
        initialNotificationTitle: "Background Service is active!",
        initialNotificationContent: "Waiting for receive data....",
        foregroundServiceTypes: [
          AndroidForegroundType.dataSync,
          AndroidForegroundType.connectedDevice,
        ],
      ),
      iosConfiguration: IosConfiguration(onForeground: onStart, onBackground: onIosBackground),
    );
  }

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();
    WidgetsFlutterBinding.ensureInitialized();
    return true;
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();
    WidgetsFlutterBinding.ensureInitialized();

    await initBackgroundLocalization();

    final localNotification = FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings initializationSettings = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );

    await localNotification.initialize(
      settings: const InitializationSettings(android: initializationSettings),
    );

    final prefsOption = const SharedPreferencesAsyncAndroidOptions(
      backend: SharedPreferencesAndroidBackendLibrary.SharedPreferences,
      originalSharedPreferencesOptions: AndroidSharedPreferencesStoreOptions(
        fileName: 'settings_data',
      ),
    );

    final settingPrefs = SharedPreferencesAsync(options: prefsOption);

    bool isAppInForeground = true;

    service.on('app_lifecycle_state_changed').listen((data) {
      if (data != null) {
        isAppInForeground = (data['lifecycle_state'] == AppLifecycleState.resumed.name);

        if (kDebugMode) {
          debugPrint(
            "[Background Service] User position status updated: ${isAppInForeground ? 'Inside App' : 'Outside App'}",
          );
        }
      }
    });

    service.on('update_locale').listen((data) async {
      if (data != null && data['locale'] != null) {
        final String langCode = data['locale'] as String;
        await initBackgroundLocalization(Locale(langCode));

        if (kDebugMode) {
          debugPrint("[Background Service] Locale dynamically updated to: $langCode");
        }
      }
    });

    service
        .on('ble_connection_state_changed')
        .listen(
          (data) async {
            if (data == null) return;

            if (kDebugMode) {
              debugPrint("[Background Service] Received ble connection state data: $data");
            }

            String bleName = data['ble_name'] ?? "Unknown";
            String bleDescription = "";
            BleConnectionState? bleState;

            try {
              bleState = BleConnectionState.values.byName(data['ble_state']);
            } catch (_, trace) {
              if (kDebugMode) {
                debugPrintStack(
                  stackTrace: trace,
                  label: "[Background Service] Error occurred while parsing BLE state",
                );
              }
            }

            if (bleState != null) {
              if (bleState == BleConnectionState.reconnected) {
                bleDescription = LocaleKeys.notification_bluetooth_description_reconnect_success;
              } else if (bleState == BleConnectionState.disconnected) {
                bleDescription = LocaleKeys.notification_bluetooth_description_connection_lost;
              }
            } else {
              bleDescription = LocaleKeys.notification_bluetooth_description_unknown_state;
            }

            if (!isAppInForeground) {
              await localNotification.show(
                id: bleNotificationId,
                title: LocaleKeys.notification_bluetooth_title.tr(),
                body: bleDescription.tr(namedArgs: {'name': bleName}),
                notificationDetails: const NotificationDetails(
                  android: AndroidNotificationDetails(
                    channelId,
                    "Background Monitor Service",
                    channelDescription: "Notification for background monitor service",
                    importance: Importance.max,
                    priority: Priority.high,
                    ongoing: true,
                  ),
                ),
                payload: const BluetoothMenuRoute().location,
              );
              return;
            }

            service.invoke('ble_toast_callback', {
              'message': bleDescription.tr(namedArgs: {'name': bleName}),
            });
          },
          onError: (_, trace) {
            if (kDebugMode) {
              debugPrintStack(
                stackTrace: trace,
                label: "[Background Service] Error occurred while processing BLE connection state",
              );
            }
          },
        );

    service.on('system_data_received').listen((data) async {
      if (data == null) return;

      if (kDebugMode) {
        debugPrint("[Background Service] Received system data: $data");
      }

      Map<String, dynamic> decodedData = {};
      try {
        decodedData = jsonDecode(data['data']) as Map<String, dynamic>;
      } catch (_, trace) {
        if (kDebugMode) {
          debugPrintStack(
            stackTrace: trace,
            label: "[Background Service] Error occurred while decoding system data",
          );
        }
      }

      if (decodedData.isNotEmpty) {
        try {
          if (decodedData['type'] == "SIM_QUOTA_DETAILS") {
            String simData = jsonEncode(decodedData['data'] as Map<String, dynamic>);
            if (await settingPrefs.containsKey('sim_quota_data')) {
              String? currentSimData = await settingPrefs.getString('sim_quota_data');
              if (currentSimData != null) {
                bool isDataChange = simData.compareTo(currentSimData) != 0;
                if (isDataChange) {
                  settingPrefs.setString('sim_quota_data', simData);
                }
              }
            } else {
              settingPrefs.setString('sim_quota_data', simData);
            }

            if (kDebugMode) {
              debugPrint("[Background Service] SIM data: $simData");
            }
          }
        } catch (_, trace) {
          if (kDebugMode) {
            debugPrintStack(
              stackTrace: trace,
              label: "[Background Service] Error occurred while processing system data",
            );
          }
        }
      }
    });

    Timer.periodic(const Duration(hours: 6), (timer) async {
      bool notifySIMExpired = await settingPrefs.getBool('notifySIMExpired') ?? false;
      if (!notifySIMExpired) return;

      await initBackgroundLocalization();

      if (kDebugMode) {
        debugPrint("[Background Service] Checking SIM quota expired date....");
      }

      if (await settingPrefs.containsKey('sim_quota_data')) {
        String? simData = await settingPrefs.getString('sim_quota_data');
        if (simData != null) {
          Map<String, dynamic> decodedSimData = jsonDecode(simData);
          DateTime? expiredQuota;

          try {
            String rawExpiredDate = decodedSimData['expiredDateTime'].toString().replaceAll(
              '/',
              '-',
            );
            final formattedExpiredDate = DateFormat("dd-MM-yyyy HH:mm:ss");
            expiredQuota = formattedExpiredDate.parse(rawExpiredDate);
          } catch (_, stackTrace) {
            if (kDebugMode) {
              debugPrintStack(
                stackTrace: stackTrace,
                label: "[Background Service] Error occurred while parsing expired date",
              );
            }
          }

          if (expiredQuota != null) {
            Set<int> notifyDay = {15, 10, 5, 3, 2, 1};
            DateTime currentDate = DateTime.now();

            // Calculate the number of days remaining until the SIM quota expires
            final start = DateTime(currentDate.year, currentDate.month, currentDate.day);
            final end = DateTime(expiredQuota.year, expiredQuota.month, expiredQuota.day);

            final daysRemaining = end.difference(start).inDays;

            String simDescription = "";
            if (currentDate.isAfter(expiredQuota)) {
              simDescription = LocaleKeys.notification_esp32_sim_description_has_expired;

              if (kDebugMode) {
                debugPrint("[Background Service] SIM quota has expired!");
              }
            } else if (notifyDay.contains(daysRemaining)) {
              simDescription = LocaleKeys.notification_esp32_sim_description_is_about_expired;

              if (kDebugMode) {
                debugPrint("[Background Service] Quota expires in $daysRemaining day(s)");
              }
            } else {
              if (kDebugMode) {
                debugPrint("[Background Service] SIM quota still enough.");
              }
              return;
            }

            if (!isAppInForeground) {
              await localNotification.show(
                id: simNotificationId,
                title: LocaleKeys.notification_esp32_sim_title.tr(),
                body: simDescription.tr(namedArgs: {'remaining': daysRemaining.toString()}),
                notificationDetails: const NotificationDetails(
                  android: AndroidNotificationDetails(
                    channelId,
                    "Background Monitor Service",
                    channelDescription: "Notification for background monitor service",
                    importance: Importance.max,
                    priority: Priority.high,
                    ongoing: true,
                  ),
                ),
              );
              return;
            }

            service.invoke('sim_toast_callback', {
              'message': simDescription.tr(namedArgs: {'remaining': daysRemaining.toString()}),
            });
          }
        }
      }
    });
  }
}
