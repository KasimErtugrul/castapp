// lib/core/utils/error_message.dart
import 'package:flutter/foundation.dart';

String friendlyErrorMessage(Object error) {
  debugPrint('[Error] $error');
  final text = error.toString();
  final isNetwork = text.contains('SocketException') ||
      text.contains('Failed host lookup') ||
      text.contains('ClientException') ||
      text.contains('TimeoutException');

  return isNetwork
      ? 'İnternet bağlantınızı kontrol edip tekrar deneyin.'
      : 'Bir sorun oluştu. Lütfen tekrar deneyin.';
}