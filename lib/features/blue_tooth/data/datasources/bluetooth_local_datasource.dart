import 'dart:async';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothLocalDataSource {
  // We no longer need the 'flutterBlue' instance variable.

  Future<bool> turnOn() async {
    try {
      // Use the static class name directly
      await FlutterBluePlus.turnOn();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> connectToDevice(String deviceId) async {
    try {
      // Create the device object from the ID directly
      final device = BluetoothDevice.fromId(deviceId);

      await device.connect(
        autoConnect: false,
        timeout: const Duration(seconds: 10),
        license: License.free, // Placeholder, replace with actual license if required
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      // FlutterBluePlus.connectedDevices is now a getter/property
      final connectedDevices = FlutterBluePlus.connectedDevices;
      for (final device in connectedDevices) {
        await device.disconnect();
      }
    } catch (e) {
      // Log error
    }
  }

  Stream<List<ScanResult>> scanResults() {
    return FlutterBluePlus.scanResults;
  }

  Stream<bool> isScanning() {
    return FlutterBluePlus.isScanning;
  }

  void startScan() {
    FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 30),
    );
  }

  void stopScan() {
    FlutterBluePlus.stopScan();
  }

  Stream<BluetoothConnectionState> connectionState(String deviceId) {
    final device = BluetoothDevice.fromId(deviceId);
    return device.connectionState;
  }
}