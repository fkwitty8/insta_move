import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/entities/bluetooth_device.dart';

abstract class BluetoothRepository {
  Future<bool> turnOnBluetooth();
  Future<bool> connectToDevice(String deviceId);// Stream of real devices
  Future<void> disconnectDevice();

  void startScan();
  void stopScan();

  // Streams for real-time updates
  Stream<List<BluetoothDeviceEntity>> get scannedDevicesStream;
  Stream<BluetoothDeviceEntity?> get connectedDeviceStream;
  Stream<bool> get isScanningStream;
  Stream<String?> get errorStream;

}