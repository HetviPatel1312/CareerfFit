import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'smart_network_detector.dart';

/// Network configuration utility for managing backend server URL
/// This allows users to configure the backend server IP address
/// for connecting from physical devices on the same network
class NetworkConfig {
  static const String _backendUrlKey = 'backend_url';
  
  /// Get the configured backend URL
  /// Returns null if not configured (will use default)
  static Future<String?> getBackendUrl() async {
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_backendUrlKey);
  }
  
  /// Set the backend server URL
  /// [url] should be in format: http://192.168.x.x:8080 or http://10.0.2.2:8080
  /// The /api suffix will be added automatically
  static Future<void> setBackendUrl(String url) async {
    // Clean the URL - remove trailing slashes and /api if present
    String cleanUrl = url.trim();
    if (cleanUrl.endsWith('/api')) {
      cleanUrl = cleanUrl.substring(0, cleanUrl.length - 4);
    }
    if (cleanUrl.endsWith('/')) {
      cleanUrl = cleanUrl.substring(0, cleanUrl.length - 1);
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_backendUrlKey, cleanUrl);
    
    // Clear auto-detected URL when user manually sets URL
    await SmartNetworkDetector.clearAutoDetection();
  }
  
  /// Clear the configured backend URL (will use default)
  static Future<void> clearBackendUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_backendUrlKey);
  }
  
  /// Get the default backend URL based on platform
  /// This now uses SmartNetworkDetector for automatic detection
  static Future<String> getDefaultBackendUrl() async {
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    // Use smart detection
    return await SmartNetworkDetector.getBestBackendUrl();
  }
  
  /// Get the current effective backend URL (configured or default)
  static Future<String> getEffectiveBackendUrl() async {
    final configured = await getBackendUrl();
    if (configured != null && configured.isNotEmpty) {
      return configured;
    }
    return await SmartNetworkDetector.getBestBackendUrl();
  }
  
  /// Validate if a URL is properly formatted
  static bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }
  
  /// Get instructions for finding your computer's IP address
  static String getIpFindingInstructions() {
    return '''
To find your computer's IP address:

Windows:
  1. Open Command Prompt
  2. Type: ipconfig
  3. Look for "IPv4 Address" under your active network adapter
  4. Common formats: 192.168.0.x or 192.168.1.x

Mac/Linux:
  1. Open Terminal
  2. Type: ifconfig (Mac) or ip addr (Linux)
  3. Look for "inet" address under your active network interface

Then enter: http://YOUR_IP:8080
Example: http://192.168.0.106:8080

Note: Make sure your phone and computer are on the same Wi-Fi network!

💡 The app will try to auto-detect the backend, but you can configure it manually if needed.
''';
  }
}
