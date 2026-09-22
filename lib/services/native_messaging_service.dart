import 'package:flutter/services.dart';

class NativeMessagingService {
  static const MethodChannel _channel = MethodChannel('com.bae.app/messaging');

  static Future<String> showMessageCompose({
    required String recipient,
    String body = '',
  }) async {
    try {
      final result = await _channel.invokeMethod<String>('showMessageCompose', {
        'recipient': recipient,
        'body': body,
      });
      return result ?? 'unknown';
    } on PlatformException catch (e) {
      return 'error: ${e.message}';
    }
  }
}