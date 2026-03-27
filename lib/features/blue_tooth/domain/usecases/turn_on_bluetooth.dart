import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/repositories/bluetooth_repository.dart';

class TurnOnBluetooth {
  final BluetoothRepository repository;
  TurnOnBluetooth(this.repository);

  Future<bool> call() async {
    return await repository.turnOnBluetooth();
  }
}