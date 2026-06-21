import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class FraudDetectionEngineSDK {
  final String apiUrl;
  final String clientApiKey;
  
  int _charCount = 0;
  DateTime? _typeStartTime;

  FraudDetectionEngineSDK({required this.apiUrl, required this.clientApiKey});

  Future<Map<String, dynamic>> getDeviceInfo() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    Map<String, dynamic> deviceData = {};

    if (kIsWeb) {
      deviceData = {
        'client_platform': 'WEB',
        'device_id': 'WEB_BROWSER',
        'os_version': 'CHROME',
        'device_model': 'WEB_CLIENT',
        'is_rooted_or_jailbroken': false,
      };
    } else if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      deviceData = {
        'client_platform': 'ANDROID',
        'device_id': androidInfo.id,
        'os_version': androidInfo.version.release,
        'device_model': androidInfo.model,
        'is_rooted_or_jailbroken': false,
      };
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      deviceData = {
        'client_platform': 'IOS',
        'device_id': iosInfo.identifierForVendor ?? 'UNKNOWN_IOS',
        'os_version': iosInfo.systemVersion,
        'device_model': iosInfo.name,
        'is_rooted_or_jailbroken': false,
      };
    }
    return deviceData;
  }

  void recordKeystroke(String currentText) {
    if (_typeStartTime == null) {
      _typeStartTime = DateTime.now();
    }
    _charCount = currentText.length;
  }

  double calculateTypingSpeed() {
    if (_typeStartTime == null || _charCount == 0) return 0.0;
    
    final durationInSeconds = DateTime.now().difference(_typeStartTime!).inMilliseconds / 1000.0;
    if (durationInSeconds == 0) return 0.0;
    
    double cps = _charCount / durationInSeconds;
    
    _charCount = 0;
    _typeStartTime = null;
    
    return cps;
  }

  Future<void> logEvent({
    required String accountId,
    required String eventType,
    required String description,
    bool pasteDetected = false,
    double? typingSpeed,
  }) async {
    try {
      final deviceData = await getDeviceInfo();
      
      final Map<String, dynamic> payload = {
        'account_id': accountId,
        'event_type': eventType,
        'description': description,
        'paste_detected': pasteDetected,
        'typing_speed_cps': typingSpeed,
        ...deviceData,
      };

      final response = await http.post(
        Uri.parse('$apiUrl/system-admin/fraud-detection-sdk/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $clientApiKey',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode != 201) {
        print('Fraud Detection Engine SDK Error: Failed to log event ${response.body}');
      }
    } catch (e) {
      print('Fraud Detection Engine SDK Network Error: $e');
    }
  }
}
