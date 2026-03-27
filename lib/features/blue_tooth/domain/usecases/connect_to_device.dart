import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/repositories/bluetooth_repository.dart';


class ConnectToDevice {
  final BluetoothRepository repository;
  ConnectToDevice(this.repository);

  Future<bool> call(String deviceId) async {
    return await repository.connectToDevice(deviceId);
  }
}