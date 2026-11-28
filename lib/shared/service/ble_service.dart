import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:attendance_management/shared/service/preferences_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_android/shared_preferences_android.dart';

enum BleConnectionState { disconnected, disconnecting, connecting, connected, reconnected }

enum BlePermissionStatus { request_success, request_failed, request_denied, not_support }

enum BleConnectionStatus {
  success_connect,
  success_disconnect,
  no_device_connected,
  failed_connect,
  failed_disconnect,
}

enum BleStatus {
  bt_not_support,
  scanning_success,
  initialize_success,
  initialize_failed,
  ble_stream_sub_error,
}

class BleService {
  static final BleService _instance = BleService._internal();

  factory BleService() {
    return _instance;
  }

  BleService._internal();

  final _serviceUUID = Guid(
    "3707a02f-16d0-4b0f-8465-540cf4f1e049",
  ); // Service char uuid of Bluetooth
  final _charUUIDWrite = Guid(
    "d62cc1aa-931c-488d-986f-023109b1a5b7",
  ); // Write char uuid from app to ESP32
  final _charUUIDReceiver = Guid(
    "a29d643b-4fda-446d-b9fd-118f540a902d",
  ); // Notify char uuid from ESP32 to app
  final _charUUIDSystemWrite = Guid(
    "bcb02e3f-7c78-4aae-a42d-23b3a3ee6d98",
  ); // Write char uuid from app to ESP32 for system command
  final _charUUIDSystemReceiver = Guid(
    "090d493b-8be6-4a3a-8841-289afcd96584",
  ); // Notify char uuid from ESP32 to app for system command

  final Guid _gapServiceUUID = Guid("1800");
  final Guid _gapDeviceNameUUID = Guid("2A00");

  static const String _prefLastDeviceId = 'last_connected_device_id';
  static const String _prefLastDeviceName = 'last_connected_device_name';

  BluetoothDevice? _activeDevice;
  BluetoothCharacteristic? _writeCharacteristic;
  BluetoothCharacteristic? _systemWriteCharacteristic;
  StreamSubscription<BluetoothAdapterState>? _btAdapterStateSub;

  StreamSubscription<List<int>>? _btValueReceiverSub;
  StreamSubscription<List<int>>? _btSystemValueReceiverSub;

  late int _maxBTReconnectRetries;
  late bool _isAutoReconnectEnable;

  bool _isManualDisconnect = false;
  final Map<String, String> _deviceNames = {};

  final ValueNotifier<Map<BluetoothDevice, BleConnectionState>> foundDevicesList =
      ValueNotifier<Map<BluetoothDevice, BleConnectionState>>({});
  StreamSubscription<BluetoothConnectionState>? _deviceConnectionSub;
  final ValueNotifier<BleConnectionState> activeConnectionState = ValueNotifier<BleConnectionState>(
    BleConnectionState.disconnected,
  );

  final StreamController<String> _dataStreamController = StreamController<String>.broadcast();

  final PreferencesService _prefsService = PreferencesService.instance;
  late SharedPreferencesAsync _settingPrefs;

  Future<void> _loadBluetoothSetting() async {
    final prefsOption = const SharedPreferencesAsyncAndroidOptions(
      backend: SharedPreferencesAndroidBackendLibrary.SharedPreferences,
      originalSharedPreferencesOptions: AndroidSharedPreferencesStoreOptions(
        fileName: 'settings_data',
      ),
    );
    _settingPrefs = SharedPreferencesAsync(options: prefsOption);

    final savedId = await _settingPrefs.getString(_prefLastDeviceId);
    final savedName = await _settingPrefs.getString(_prefLastDeviceName);
    if (savedId != null && savedName != null) {
      _deviceNames[savedId] = savedName;
    }

    _isAutoReconnectEnable = _prefsService.btAutoReconnectNotifier.value;
    _maxBTReconnectRetries = _prefsService.btReconnectRetriesNotifier.value;

    _prefsService.btAutoReconnectNotifier.addListener(_onAutoReconnectChanged);
    _prefsService.btReconnectRetriesNotifier.addListener(_onMaxRetriesChanged);
  }

  void _onAutoReconnectChanged() {
    _isAutoReconnectEnable = _prefsService.btAutoReconnectNotifier.value;

    if (kDebugMode) {
      debugPrint("Track event: Auto reconnect setting updated to $_isAutoReconnectEnable");
    }
  }

  void _onMaxRetriesChanged() {
    _maxBTReconnectRetries = _prefsService.btReconnectRetriesNotifier.value;

    if (kDebugMode) {
      debugPrint(
        "Track event: Max reconnect retries setting updated to ${_maxBTReconnectRetries == -1 ? "Unlimited" : _maxBTReconnectRetries} attempt(s)",
      );
    }
  }

  Future<BleStatus> initialize() async {
    if (!await FlutterBluePlus.isSupported) {
      if (kDebugMode) {
        debugPrint("Bluetooth isn't support in this device!");
      }
      return BleStatus.bt_not_support;
    }

    await _loadBluetoothSetting();

    _btAdapterStateSub?.cancel();
    _btAdapterStateSub = FlutterBluePlus.adapterState.listen(
      (state) {
        if (kDebugMode) {
          debugPrint("Bluetooth adapter state changed: $state");
        }

        if (state == BluetoothAdapterState.on) {
          if (kDebugMode) {
            debugPrint("Bluetooth is on.");
          }
          if (_isAutoReconnectEnable && (_activeDevice == null || !_activeDevice!.isConnected)) {
            _reconnectLastDevice();
          }
        } else if (state == BluetoothAdapterState.off) {
          if (kDebugMode) {
            debugPrint("Bluetooth is off.");
          }
        }
      },
      onError: (e) {
        if (kDebugMode) {
          debugPrintStack(stackTrace: e, label: "Error during bluetooth adapter state stream");
        }
        return BleStatus.ble_stream_sub_error;
      },
    );

    if (!kIsWeb && Platform.isAndroid) {
      try {
        await FlutterBluePlus.turnOn();
      } catch (e) {
        if (kDebugMode) {
          debugPrint("Error during bluetooth turn on: $e");
        }
      }
    }

    FlutterBackgroundService().on('send_system_ble_command').listen((event) {
      if (event != null && event['data'] != null) {
        if (_activeDevice != null) {
          sendSystemBluetoothData(_activeDevice!, event['data'].toString());
        }
      }
    });

    return BleStatus.initialize_success;
  }

  Future<({BlePermissionStatus status, Permission? permission})> requestPermissions() async {
    if (Platform.isAndroid) {
      final requiredPermissions = [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.bluetoothAdvertise,
        Permission.locationWhenInUse,
      ];

      try {
        final statuses = await requiredPermissions.request();
        for (final permission in requiredPermissions) {
          if (statuses[permission] != PermissionStatus.granted) {
            if (kDebugMode) {
              debugPrint("Permission denied: $permission");
            }

            return (status: BlePermissionStatus.request_denied, permission: permission);
          }
        }
        return (status: BlePermissionStatus.request_success, permission: null);
      } catch (e) {
        return (status: BlePermissionStatus.request_failed, permission: null);
      }
    }
    return (status: BlePermissionStatus.not_support, permission: null);
  }

  Future<BleStatus> startScanning() async {
    final currentMap = <BluetoothDevice, BleConnectionState>{};
    if (_activeDevice != null && _activeDevice!.isConnected) {
      currentMap[_activeDevice!] = BleConnectionState.connected;
    }
    foundDevicesList.value = currentMap;

    final btScanResultSub = FlutterBluePlus.onScanResults.listen(
      (results) {
        if (results.isNotEmpty) {
          for (final result in results) {
            BluetoothDevice device = result.device;

            if (result.advertisementData.advName.isNotEmpty) {
              _deviceNames[device.remoteId.str] = result.advertisementData.advName;
            } else if (device.platformName.isNotEmpty) {
              _deviceNames[device.remoteId.str] = device.platformName;
            }

            if (!foundDevicesList.value.containsKey(device)) {
              foundDevicesList.value = Map.from(foundDevicesList.value)
                ..[device] = BleConnectionState.disconnected;

              if (kDebugMode) {
                debugPrint(
                  "Found device: ${device.remoteId} - ${device.platformName.isEmpty ? "Unknown Device" : device.platformName}",
                );
              }
            }
          }
        }
      },
      onError: (e) {
        if (kDebugMode) {
          debugPrintStack(stackTrace: e, label: "Error during bluetooth scan result stream");
        }
        return BleStatus.ble_stream_sub_error;
      },
      cancelOnError: true,
    );

    FlutterBluePlus.cancelWhenScanComplete(btScanResultSub);
    await FlutterBluePlus.startScan(timeout: 10.seconds);
    await FlutterBluePlus.isScanning.where((value) => !value).first;
    return BleStatus.scanning_success;
  }

  Future<BleConnectionStatus> connectToDevice(BluetoothDevice device) async {
    if (kDebugMode) {
      debugPrint("Connecting to device ${device.remoteId}");
    }

    _isManualDisconnect = false;
    _updateDeviceState(device, BleConnectionState.connecting);

    try {
      await device.connect(license: License.nonprofit, mtu: 517);
      _activeDevice = device;

      String deviceName = getDeviceName(device);
      await _settingPrefs.setString(_prefLastDeviceId, device.remoteId.str);
      if (deviceName.isNotEmpty) {
        await _settingPrefs.setString(_prefLastDeviceName, deviceName);
      }

      await _setupServicesAndCharacteristics(device);
      _listenToConnectionChanges(device);

      if (kDebugMode) {
        debugPrint('Connected to device ${deviceName.isEmpty ? "Unknown Device" : deviceName}');
      }

      _updateDeviceState(device, BleConnectionState.connected);
      return BleConnectionStatus.success_connect;
    } catch (_, trace) {
      if (kDebugMode) {
        debugPrintStack(stackTrace: trace, label: "Error during device connection");
      }

      _updateDeviceState(device, BleConnectionState.disconnected);
      return BleConnectionStatus.failed_connect;
    }
  }

  Future<BleConnectionStatus> disconnectFromDevice() async {
    _deviceConnectionSub?.cancel();
    _btValueReceiverSub?.cancel();
    _btSystemValueReceiverSub?.cancel();

    _isManualDisconnect = true;

    if (_activeDevice != null) {
      final device = _activeDevice!;
      _updateDeviceState(device, BleConnectionState.disconnecting);

      if (kDebugMode) {
        debugPrint("Disconnecting from device ${device.remoteId}");
      }

      try {
        await device.disconnect();
      } catch (_, trace) {
        if (kDebugMode) {
          debugPrintStack(stackTrace: trace, label: "Error during device disconnection");
        }
        return BleConnectionStatus.failed_disconnect;
      } finally {
        _updateDeviceState(device, BleConnectionState.disconnected);
        _writeCharacteristic = null;
        _systemWriteCharacteristic = null;
        _activeDevice = null;
      }

      return BleConnectionStatus.success_disconnect;
    }

    return BleConnectionStatus.no_device_connected;
  }

  Future<void> _reconnectLastDevice() async {
    if (_activeDevice != null && _activeDevice!.isConnected) return;

    final savedId = await _settingPrefs.getString(_prefLastDeviceId);

    if (savedId != null && savedId.isNotEmpty) {
      if (kDebugMode) {
        debugPrint("Found saved device ID: $savedId. Reconnecting...");
      }

      final device = BluetoothDevice.fromId(savedId);
      await connectToDevice(device);
    }
  }

  Future<void> _startAutoReconnect(BluetoothDevice device) async {
    int attempt = 0;
    int maxAttempts = _maxBTReconnectRetries;

    if (kDebugMode) {
      debugPrint("Starting auto-reconnect for ${device.remoteId}...");
    }

    while (!device.isConnected && (maxAttempts == -1 || attempt < maxAttempts)) {
      attempt++;
      _updateDeviceState(device, BleConnectionState.connecting);

      final delay = (attempt * 2).clamp(2, 10);
      await Future.delayed(Duration(seconds: delay));

      if (_isManualDisconnect) break;

      try {
        if (kDebugMode) {
          debugPrint("Reconnecting... Attempt $attempt");
        }

        await device.connect(
          license: License.nonprofit,
          mtu: 517,
          timeout: const Duration(seconds: 10),
        );

        if (device.isConnected) {
          if (kDebugMode) {
            debugPrint("Successfully reconnected to ${getDeviceName(device)}");
          }

          await _setupServicesAndCharacteristics(device);
          _listenToConnectionChanges(device);
          _updateDeviceState(device, BleConnectionState.connected);

          FlutterBackgroundService().invoke('ble_connection_state_changed', {
            'ble_name': getDeviceName(device),
            'ble_state': BleConnectionState.reconnected.name,
          });
          return;
        }
      } catch (_, trace) {
        if (kDebugMode) {
          debugPrintStack(
            stackTrace: trace,
            label: "Error during device reconnection: $attempt Attempt",
          );
        }
      }
    }

    _updateDeviceState(device, BleConnectionState.disconnected);
  }

  void _listenToConnectionChanges(BluetoothDevice device) {
    _deviceConnectionSub?.cancel();
    _deviceConnectionSub = device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected) {
        if (kDebugMode) {
          debugPrint("Device ${getDeviceName(device)} disconnected.");
        }

        _btValueReceiverSub?.cancel();
        _btSystemValueReceiverSub?.cancel();

        _deviceConnectionSub?.cancel();
        _writeCharacteristic = null;
        _systemWriteCharacteristic = null;

        _updateDeviceState(device, BleConnectionState.disconnected);

        FlutterBackgroundService().invoke('ble_connection_state_changed', {
          'ble_name': getDeviceName(device),
          'ble_state': BleConnectionState.disconnected.name,
        });

        if (_isAutoReconnectEnable) {
          if (kDebugMode) {
            debugPrint(
              "Unexpected disconnect detected! Trying to reconnecting to bluetooth device....",
            );
          }

          _startAutoReconnect(device);
        }
      }
    });
  }

  Future<bool> sendBluetoothData(BluetoothDevice device, String data) async {
    if (_activeDevice == null || !_activeDevice!.isConnected || _writeCharacteristic == null) {
      if (kDebugMode) {
        debugPrint("No active connection to send data.");
      }
      return false;
    }

    try {
      String rawData = data.trim();
      List<int> encodedData = utf8.encode(rawData);
      await _writeCharacteristic!.write(encodedData);
      return true;
    } catch (_, trace) {
      if (kDebugMode) {
        debugPrintStack(
          stackTrace: trace,
          label: "Error sending data to device ${getDeviceName(device)}",
        );
      }
      return false;
    }
  }

  Future<bool> sendSystemBluetoothData(BluetoothDevice device, String data) async {
    if (_activeDevice == null ||
        !_activeDevice!.isConnected ||
        _systemWriteCharacteristic == null) {
      if (kDebugMode) {
        debugPrint("No active connection to send data.");
      }
      return false;
    }

    try {
      String rawData = data.trim();
      List<int> encodedData = utf8.encode(rawData);
      await _systemWriteCharacteristic!.write(encodedData);
      return true;
    } catch (_, trace) {
      if (kDebugMode) {
        debugPrintStack(
          stackTrace: trace,
          label: "Error sending system data to device ${getDeviceName(device)}",
        );
      }
      return false;
    }
  }

  Future<void> _setupServicesAndCharacteristics(BluetoothDevice device) async {
    final services = await device.discoverServices();

    for (final service in services) {
      if (service.uuid == _gapServiceUUID) {
        for (final character in service.characteristics) {
          if (character.uuid == _gapDeviceNameUUID) {
            try {
              final bytes = await character.read();
              final gapName = utf8.decode(bytes).trim();
              if (gapName.isNotEmpty) {
                _deviceNames[device.remoteId.str] = gapName;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(_prefLastDeviceName, gapName);
                foundDevicesList.value = Map.from(foundDevicesList.value);
              }
            } catch (_) {}
          }
        }
      }

      if (service.uuid == _serviceUUID) {
        for (final character in service.characteristics) {
          if (character.uuid == _charUUIDWrite) {
            _writeCharacteristic = character;
          }

          if (character.uuid == _charUUIDSystemWrite) {
            _systemWriteCharacteristic = character;
          }

          if (character.uuid == _charUUIDReceiver) {
            await character.setNotifyValue(true);
            _btValueReceiverSub?.cancel();
            _btValueReceiverSub = character.onValueReceived.listen((value) {
              try {
                final receivedData = utf8.decode(value, allowMalformed: false).trim();
                if (receivedData.isNotEmpty) {
                  _dataStreamController.add(receivedData);
                }
              } catch (_, trace) {
                if (kDebugMode) {
                  debugPrintStack(
                    stackTrace: trace,
                    label: 'Error decoding received data from ${getDeviceName(device)}',
                  );
                }
              }
            });
          }

          if (character.uuid == _charUUIDSystemReceiver) {
            await character.setNotifyValue(true);
            _btSystemValueReceiverSub?.cancel();
            _btSystemValueReceiverSub = character.onValueReceived.listen((value) {
              try {
                final receivedData = utf8.decode(value, allowMalformed: false).trim();
                if (receivedData.isNotEmpty) {
                  FlutterBackgroundService().invoke('system_data_received', {'data': receivedData});
                }
              } catch (_, trace) {
                if (kDebugMode) {
                  debugPrintStack(
                    stackTrace: trace,
                    label: 'Error decoding received system data from ${getDeviceName(device)}',
                  );
                }
              }
            });
          }
        }
      }
    }
  }

  void _updateDeviceState(BluetoothDevice device, BleConnectionState state) {
    activeConnectionState.value = state;
    foundDevicesList.value = Map.from(foundDevicesList.value)..[device] = state;
  }

  String getDeviceName(BluetoothDevice device) {
    if (device.platformName.isNotEmpty) {
      _deviceNames[device.remoteId.str] = device.platformName;
      return device.platformName;
    }

    if (device.advName.isNotEmpty) {
      _deviceNames[device.remoteId.str] = device.advName;
      return device.advName;
    }

    if (_deviceNames.containsKey(device.remoteId.str)) {
      return _deviceNames[device.remoteId.str]!;
    }
    return "";
  }

  void dispose() {
    _deviceConnectionSub?.cancel();
    _btAdapterStateSub?.cancel();
    _btValueReceiverSub?.cancel();
    _btSystemValueReceiverSub?.cancel();
    _dataStreamController.close();

    _prefsService.btAutoReconnectNotifier.removeListener(_onAutoReconnectChanged);
    _prefsService.btReconnectRetriesNotifier.removeListener(_onMaxRetriesChanged);
  }

  BluetoothDevice? get connectedDevice => _activeDevice;

  bool get isConnected => _activeDevice?.isConnected ?? false;

  Stream<String> get dataStream => _dataStreamController.stream;
}
