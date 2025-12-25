import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  // Dynamic base URL based on platform
  static String get baseUrl {
    if (kIsWeb) {
      // For web (Chrome), use localhost
      return 'http://localhost:8080/api';
    } else if (Platform.isAndroid || Platform.isIOS) {
      // For mobile devices, use your local network IP
      // IMPORTANT: Update this IP if your computer's local IP changes
      return 'http://192.168.0.106:8080/api';
    } else {
      // For desktop (Windows, macOS, Linux), use localhost
      return 'http://localhost:8080/api';
    }
  }
  
  // Helper method to check if backend is reachable
  static String getBackendInfo() {
    if (kIsWeb) {
      return 'Using localhost (web)';
    } else if (Platform.isAndroid || Platform.isIOS) {
      return 'Using 192.168.0.106 (mobile)';
    } else {
      return 'Using localhost (desktop)';
    }
  }
}
