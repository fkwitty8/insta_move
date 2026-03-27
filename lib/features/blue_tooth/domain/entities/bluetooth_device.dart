class BluetoothDeviceEntity {
  final String id;
  final String name;
  final String? address;
  final int rssi; // Signal strength
  final bool isConnected;

  const BluetoothDeviceEntity({
    required this.id,
    required this.name,
    this.address,
    this.rssi = 0,
    this.isConnected = false,
  });

  BluetoothDeviceEntity copyWith({
    String? id,
    String? name,
    String? address,
    int? rssi,
    bool? isConnected,
  }) {
    return BluetoothDeviceEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      rssi: rssi ?? this.rssi,
      isConnected: isConnected ?? this.isConnected,
    );
  }
}