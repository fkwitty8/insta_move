import 'package:flutter/material.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/entities/bluetooth_device.dart';

class DeviceTile extends StatelessWidget {
  final BluetoothDeviceEntity device;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;
  final bool isConnected;
  final bool isConnecting;

  const DeviceTile({
    super.key,
    required this.device,
    required this.onConnect,
    required this.onDisconnect,
    required this.isConnected,
    this.isConnecting = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        Icons.bluetooth,
        color: _getSignalStrengthColor(device.rssi),
      ),
      title: Text(
        device.name,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(device.address ?? 'No address'),
          if (device.rssi != 0)
            Text(
              'Signal: ${device.rssi} dBm',
              style: TextStyle(
                fontSize: 12,
                color: _getSignalStrengthColor(device.rssi),
              ),
            ),
        ],
      ),
      trailing: _buildTrailing(context),
      onTap: isConnected ? onDisconnect : onConnect,
    );
  }

  Widget _buildTrailing(BuildContext context) {
    if (isConnecting) {
      return const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (isConnected) {
      return const Icon(Icons.bluetooth_connected, color: Colors.blue);
    }

    return ElevatedButton(
      onPressed: onConnect,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(80, 36),
      ),
      child: const Text('Connect'),
    );
  }

  Color _getSignalStrengthColor(int rssi) {
    if (rssi > -50) return Colors.green;
    if (rssi > -70) return Colors.orange;
    return Colors.red;
  }
}