import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/application/bluetooth_provider.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/presentation/widgets/device_tile.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/presentation/widgets/connection_status.dart';

class BluetoothPage extends StatefulWidget {
  const BluetoothPage({super.key});

  @override
  State<BluetoothPage> createState() => _BluetoothPageState();
}

class _BluetoothPageState extends State<BluetoothPage> {
  @override
  void initState() {
    super.initState();
    // Auto-turn on Bluetooth when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BluetoothProvider>().turnOn();
    });
  }

  @override
  void dispose() {
    // Stop scanning when leaving page
    context.read<BluetoothProvider>().stopDeviceScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bluetooth Connection'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bluetooth),
            onPressed: () => context.read<BluetoothProvider>().turnOn(),
            tooltip: 'Turn on Bluetooth',
          ),
        ],
      ),
      body: Consumer<BluetoothProvider>(
        builder: (context, provider, _) {
          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.clearError(),
                    child: const Text('Dismiss'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Connection status
              ConnectionStatus(
                isConnected: provider.connectedDevice != null,
                deviceName: provider.connectedDevice?.name,
                onDisconnect: () => provider.disconnect(),
              ),

              const Divider(),

              // Scan control
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      onPressed: provider.isScanning
                          ? null
                          : () => provider.startDeviceScan(),
                      icon: const Icon(Icons.search),
                      label: const Text('Start Scan'),
                    ),
                    ElevatedButton.icon(
                      onPressed: !provider.isScanning
                          ? null
                          : () => provider.stopDeviceScan(),
                      icon: const Icon(Icons.stop),
                      label: const Text('Stop Scan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),

              // Devices list
              Expanded(
                child: provider.isScanning && provider.devices.isEmpty
                    ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Scanning for devices...'),
                    ],
                  ),
                )
                    : ListView.builder(
                  itemCount: provider.devices.length,
                  itemBuilder: (ctx, index) {
                    final device = provider.devices[index];
                    final isConnected = provider.connectedDevice?.id == device.id;

                    return DeviceTile(
                      device: device,
                      onConnect: () => provider.connect(device.id),
                      onDisconnect: () => provider.disconnect(),
                      isConnected: isConnected,
                      isConnecting: false, // You can track connecting state
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: context.watch<BluetoothProvider>().isScanning
          ? null
          : FloatingActionButton(
        onPressed: () => context.read<BluetoothProvider>().startDeviceScan(),
        child: const Icon(Icons.bluetooth_searching),
      ),
    );
  }
}