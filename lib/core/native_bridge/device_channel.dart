import 'package:flutter/services.dart';

class DeviceControlChannel {
  static const MethodChannel _channel =
      MethodChannel('com.custom.iostheme/device_control');

  static Future<double> getBrightness() async {
    try {
      final result = await _channel.invokeMethod<double>('getBrightness');
      return result ?? 0.5;
    } catch (_) {
      return 0.5;
    }
  }

  static Future<bool> setBrightness(double value) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'setBrightness',
        {'value': value.clamp(0.05, 1.0)},
      );
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<double> getVolume() async {
    try {
      final result = await _channel.invokeMethod<double>('getVolume');
      return result ?? 0.5;
    } catch (_) {
      return 0.5;
    }
  }

  static Future<void> setVolume(double value) async {
    try {
      await _channel.invokeMethod(
        'setVolume',
        {'value': value.clamp(0.0, 1.0)},
      );
    } catch (_) {}
  }

  static Future<bool> toggleFlashlight(bool state) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'toggleFlashlight',
        {'state': state},
      );
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openWifiPanel() async {
    try {
      await _channel.invokeMethod('openWifiPanel');
    } catch (_) {}
  }

  static Future<void> openBluetoothSettings() async {
    try {
      await _channel.invokeMethod('openBluetoothSettings');
    } catch (_) {}
  }

  static Future<int> getBatteryLevel() async {
    try {
      final level = await _channel.invokeMethod<int>('getBatteryLevel');
      return level ?? 85;
    } catch (_) {
      return 85;
    }
  }

  static Future<void> startOverlayService() async {
    try {
      await _channel.invokeMethod('startOverlayService');
    } catch (_) {}
  }

  static Future<void> requestWriteSettings() async {
    try {
      await _channel.invokeMethod('requestWriteSettings');
    } catch (_) {}
  }
}
