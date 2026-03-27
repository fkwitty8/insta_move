import 'package:africa_free_routing_btcamp/features/blue_tooth/domain/repositories/bluetooth_repository.dart';

class StopScan {
  final BluetoothRepository repository;

  StopScan(this.repository);

  void call() {
    repository.stopScan();
  }
}