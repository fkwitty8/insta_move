import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:africa_free_routing_btcamp/core/utils/logger.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/data/datasources/bluetooth_local_datasource.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/data/models/bluetooth_device_model.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/entities/bluetooth_device.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/repositories/bluetooth_repository.dart';

class BluetoothRepositoryImpl implements BluetoothRepository {
  final BluetoothLocalDataSource dataSource;

  // Stream controllers
  final _scannedDevicesController = StreamController<List<BluetoothDeviceEntity>>.broadcast();
  final _connectedDeviceController = StreamController<BluetoothDeviceEntity?>.broadcast();
  final _isScanningController = StreamController<bool>.broadcast();
  final _errorController = StreamController<String?>.broadcast();

  // Internal state
  List<BluetoothDeviceEntity> _scannedDevices = [];
  BluetoothDeviceEntity? _connectedDevice;
  bool _isScanning = false;

  // Subscriptions
  StreamSubscription<List<ScanResult>>? _scanResultsSubscription;
  StreamSubscription<bool>? _isScanningSubscription;
  StreamSubscription<BluetoothConnectionState>? _connectionStateSubscription;
  String? _currentConnectedDeviceId;

  BluetoothRepositoryImpl(this.dataSource) {
    _setupStreamSubscriptions();
  }

  void _setupStreamSubscriptions() {
    // Listen to scan results
    _scanResultsSubscription = dataSource.scanResults().listen(
          (scanResults) {
        _updateScannedDevices(scanResults);
      },
      onError: (error) {
        AppLogger.error('Scan results error', error);
        _errorController.add('Scan error: $error');
      },
    );

    // Listen to scanning state
    _isScanningSubscription = dataSource.isScanning().listen(
          (isScanning) {
        _isScanning = isScanning;
        _isScanningController.add(isScanning);
        AppLogger.info('Scanning state changed: $isScanning');
      },
    );
  }

  void _updateScannedDevices(List<ScanResult> results) {
    final devices = <BluetoothDeviceEntity>[];

    for (final result in results) {
      final existingIndex = _scannedDevices.indexWhere(
            (device) => device.id == result.device.remoteId.str,
      );

      final device = BluetoothDeviceModel.fromScanResult(result);

      if (existingIndex != -1) {
        // Update existing device
        final updatedDevice = _scannedDevices[existingIndex].copyWith(
          rssi: result.rssi,
        );
        devices.add(updatedDevice);
      } else {
        devices.add(device);
      }
    }

    // Add any devices that weren't in this scan but are still in our list
    for (final existingDevice in _scannedDevices) {
      if (!devices.any((d) => d.id == existingDevice.id)) {
        devices.add(existingDevice);
      }
    }

    // Sort by signal strength (strongest first)
    devices.sort((a, b) => b.rssi.compareTo(a.rssi));

    _scannedDevices = devices;
    _scannedDevicesController.add(_scannedDevices);
  }

  void _setupConnectionMonitoring(String deviceId) {
    // Cancel existing subscription
    _connectionStateSubscription?.cancel();

    // Listen to connection state for the specific device
    _connectionStateSubscription = dataSource.connectionState(deviceId).listen(
          (state) {
        AppLogger.info('Connection state for $deviceId: $state');

        if (state == BluetoothConnectionState.connected) {
          // Update connected device
          final device = _scannedDevices.firstWhere(
                (d) => d.id == deviceId,
            orElse: () => BluetoothDeviceEntity(
              id: deviceId,
              name: 'Connected Device',
              address: deviceId,
            ),
          );
          _connectedDevice = device.copyWith(isConnected: true);
          _connectedDeviceController.add(_connectedDevice);
          _currentConnectedDeviceId = deviceId;
          AppLogger.info('Connected to device: ${device.name}');
        } else if (state == BluetoothConnectionState.disconnected) {
          // Clear connected device
          _connectedDevice = null;
          _connectedDeviceController.add(null);
          _currentConnectedDeviceId = null;
          AppLogger.info('Disconnected from device');
        }
      },
      onError: (error) {
        AppLogger.error('Connection state error', error);
        _errorController.add('Connection error: $error');
      },
    );
  }

  @override
  Future<bool> turnOnBluetooth() async {
    try {
      AppLogger.info('Turning on Bluetooth');
      final success = await dataSource.turnOn();
      if (success) {
        AppLogger.info('Bluetooth turned on successfully');
      } else {
        _errorController.add('Failed to turn on Bluetooth');
      }
      return success;
    } catch (e) {
      AppLogger.error('Error turning on Bluetooth', e);
      _errorController.add('Error: $e');
      return false;
    }
  }

  @override
  Future<bool> connectToDevice(String deviceId) async {
    try {
      final device = BluetoothDevice.fromId(deviceId);

      // 1. IMPORTANT: Stop scanning and WAIT.
      // Jumping from Scan -> Connect too fast is the #1 cause of 133.
      await FlutterBluePlus.stopScan();
      await Future.delayed(const Duration(milliseconds: 800));

      // 2. Clear the internal GATT cache if possible (Internal to FBP)
      // Some devices hold onto a "dead" connection state.

      // 3. Connect with autoConnect: true
      // This tells Android: "Connect as soon as you see this device again."
      // It is significantly more stable than a forced direct connection.
      await device.connect(
        autoConnect: true,
        timeout: const Duration(seconds: 20),    // Increase timeout for the handshake
        license: License.free, // Placeholder, replace with actual license if required
      );

      return true;
    } catch (e) {
      if (e.toString().contains('already_connected')) return true;
      AppLogger.error('Connection failed with: $e');
      return false;
    }
  }
  @override
  Future<void> disconnectDevice() async {
    try {
      AppLogger.info('Disconnecting device');
      await dataSource.disconnect();
      _connectedDevice = null;
      _connectedDeviceController.add(null);
      _currentConnectedDeviceId = null;
      AppLogger.info('Device disconnected successfully');
    } catch (e) {
      AppLogger.error('Error disconnecting device', e);
      _errorController.add('Disconnect error: $e');
    }
  }

  @override
  void startScan() {
    try {
      AppLogger.info('Starting scan');
      _scannedDevices.clear();
      _scannedDevicesController.add(_scannedDevices);
      dataSource.startScan();
    } catch (e) {
      AppLogger.error('Error starting scan', e);
      _errorController.add('Scan start error: $e');
    }
  }

  @override
  void stopScan() {
    try {
      AppLogger.info('Stopping scan');
      dataSource.stopScan();
    } catch (e) {
      AppLogger.error('Error stopping scan', e);
      _errorController.add('Scan stop error: $e');
    }
  }

  @override
  Stream<List<BluetoothDeviceEntity>> get scannedDevicesStream =>
      _scannedDevicesController.stream;

  @override
  Stream<BluetoothDeviceEntity?> get connectedDeviceStream =>
      _connectedDeviceController.stream;

  @override
  Stream<bool> get isScanningStream => _isScanningController.stream;

  @override
  Stream<String?> get errorStream => _errorController.stream;

  void dispose() {
    _scanResultsSubscription?.cancel();
    _isScanningSubscription?.cancel();
    _connectionStateSubscription?.cancel();
    _scannedDevicesController.close();
    _connectedDeviceController.close();
    _isScanningController.close();
    _errorController.close();
  }
}