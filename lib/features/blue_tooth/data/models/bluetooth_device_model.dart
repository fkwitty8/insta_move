import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/entities/bluetooth_device.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothDeviceModel extends BluetoothDeviceEntity {
  const BluetoothDeviceModel({
    required super.id,
    required super.name,
    super.address,
    super.rssi = 0,
    super.isConnected = false,
  });

  factory BluetoothDeviceModel.fromScanResult(ScanResult result) {
    return BluetoothDeviceModel(
      id: result.device.remoteId.str,
      name: result.device.name.isNotEmpty ? result.device.name : 'Unknown Device',
      address: result.device.remoteId.str,
      rssi: result.rssi,
    );
  }

  factory BluetoothDeviceModel.fromDevice(BluetoothDevice device) {
    return BluetoothDeviceModel(
      id: device.remoteId.str,
      name: device.name.isNotEmpty ? device.name : 'Unknown Device',
      address: device.remoteId.str,
    );
  }

  @override
  BluetoothDeviceModel copyWith({
    String? id,
    String? name,
    String? address,
    int? rssi,
    bool? isConnected,
  }) {
    return BluetoothDeviceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      rssi: rssi ?? this.rssi,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}
