import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:africa_free_routing_btcamp/app.dart';
import 'package:africa_free_routing_btcamp/core/utils/logger.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/application/bluetooth_provider.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/data/datasources/bluetooth_local_datasource.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/data/repositories/bluetooth_repository_impl.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/usecases/connect_to_device.dart';
import 'package:africa_free'
    '_routing_btcamp/features/blue_tooth/domain/usecases/disconnect_device.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/usecases/start_scan.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/usecases/stop_scan.dart';
import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/usecases/turn_on_bluetooth.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.info('App started');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Setup dependencies
    final bluetoothDataSource = BluetoothLocalDataSource();
    final bluetoothRepository = BluetoothRepositoryImpl(bluetoothDataSource);

    // Create use cases
    final turnOnBluetooth = TurnOnBluetooth(bluetoothRepository);
    final connectToDevice = ConnectToDevice(bluetoothRepository);
    final disconnectDevice = DisconnectDevice(bluetoothRepository);
    final startScan = StartScan(bluetoothRepository);
    final stopScan = StopScan(bluetoothRepository);

    // Create provider with streams from repository
    final bluetoothProvider = BluetoothProvider(
      turnOnBluetooth: turnOnBluetooth,
      connectToDevice: connectToDevice,
      disconnectDevice: disconnectDevice,
      startScan: startScan,
      stopScan: stopScan,
      scannedDevicesStream: bluetoothRepository.scannedDevicesStream,
      connectedDeviceStream: bluetoothRepository.connectedDeviceStream,
      isScanningStream: bluetoothRepository.isScanningStream,
      errorStream: bluetoothRepository.errorStream,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: bluetoothProvider),
        // Add other providers here
      ],
      child: MaterialApp(
        title: 'Flutter Bluetooth Demo',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const MainNavigation(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}