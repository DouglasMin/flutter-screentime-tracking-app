import 'package:flutter/services.dart';

class NotificationService {
  static const _channel = MethodChannel('com.brainrot/notifications');

  /// Request notification permission. Returns true if granted.
  Future<bool> requestPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestPermission');
      return result ?? false;
    } on PlatformException catch (e) {
      print('Notification permission error: $e');
      return false;
    }
  }
}
