abstract class Failure {}

class BluetoothFailure extends Failure {
  final String message;
  BluetoothFailure(this.message);
}

class SearchFailure extends Failure {
  final String message;
  SearchFailure(this.message);
}

