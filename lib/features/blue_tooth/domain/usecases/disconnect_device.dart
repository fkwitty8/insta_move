import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/repositories/bluetooth_repository.dart';

class DisconnectDevice {
  final BluetoothRepository repository;

  DisconnectDevice(this.repository);

  Future<void> call() async {
    await repository.disconnectDevice();
  }
}