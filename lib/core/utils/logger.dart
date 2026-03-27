import 'package:flutter/foundation.dart';

class AppLogger {
  static void info(String message) {
    debugPrint('INFO: ${DateTime.now()} - $message');
  }

  static void error(String message, [dynamic error]) {
    debugPrint('ERROR: ${DateTime.now()} - $message - $error');
  }
}