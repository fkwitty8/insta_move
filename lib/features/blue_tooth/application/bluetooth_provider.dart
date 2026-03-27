import 'dart:async';
import 'package:flutter/material.dart';
import 'package:africa_free_routing_btcamp/core/utils/logger.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/entities/bluetooth_device.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/usecases/connect_to_device.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/usecases/disconnect_device.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/usecases/start_scan.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/usecases/stop_scan.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/usecases/turn_on_bluetooth.dart';

class BluetoothProvider extends ChangeNotifier {
  final TurnOnBluetooth turnOnBluetooth;
  final ConnectToDevice connectToDevice;
  final DisconnectDevice disconnectDevice;
  final StartScan startScan;
  final StopScan stopScan;
  final Stream<List<BluetoothDeviceEntity>> scannedDevicesStream;
  final Stream<BluetoothDeviceEntity?> connectedDeviceStream;
  final Stream<bool> isScanningStream;
  final Stream<String?> errorStream;

  // Local state for UI
  List<BluetoothDeviceEntity> _devices = [];
  BluetoothDeviceEntity? _connectedDevice;
  bool _isScanning = false;
  String? _error;

  // Stream subscriptions
  late final StreamSubscription<List<BluetoothDeviceEntity>> _devicesSubscription;
  late final StreamSubscription<BluetoothDeviceEntity?> _connectedSubscription;
  late final StreamSubscription<bool> _scanningSubscription;
  late final StreamSubscription<String?> _errorSubscription;

  BluetoothProvider({
    required this.turnOnBluetooth,
    required this.connectToDevice,
    required this.disconnectDevice,
    required this.startScan,
    required this.stopScan,
    required this.scannedDevicesStream,
    required this.connectedDeviceStream,
    required this.isScanningStream,
    required this.errorStream,
  }) {
    _setupStreamListeners();
  }

  void _setupStreamListeners() {
    _devicesSubscription = scannedDevicesStream.listen((devices) {
      _devices = devices;
      notifyListeners();
    });

    _connectedSubscription = connectedDeviceStream.listen((device) {
      _connectedDevice = device;
      notifyListeners();
    });

    _scanningSubscription = isScanningStream.listen((isScanning) {
      _isScanning = isScanning;
      notifyListeners();
    });

    _errorSubscription = errorStream.listen((error) {
      if (error != null) {
        _error = error;
        AppLogger.error('Bluetooth error from stream', error);
        notifyListeners();
      }
    });
  }

  // Getters for UI
  List<BluetoothDeviceEntity> get devices => _devices;
  BluetoothDeviceEntity? get connectedDevice => _connectedDevice;
  bool get isScanning => _isScanning;
  String? get error => _error;

  // Actions
  Future<void> turnOn() async {
    clearError();
    final success = await turnOnBluetooth();
    if (success) {
      AppLogger.info('Bluetooth turned on via provider');
    }
  }

  Future<void> connect(String deviceId) async {
    clearError();
    final success = await connectToDevice(deviceId);
    if (!success) {
      _error = 'Failed to connect to device';
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    clearError();
    await disconnectDevice();
  }

  void startDeviceScan() {
    clearError();
    startScan();
  }

  void stopDeviceScan() {
    clearError();
    stopScan();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _devicesSubscription.cancel();
    _connectedSubscription.cancel();
    _scanningSubscription.cancel();
    _errorSubscription.cancel();
    super.dispose();
  }
}