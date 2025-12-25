import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

/// Smart network detector that automatically finds the correct backend URL
/// Works on Web, Android Emulator, and Physical Devices
class SmartNetworkDetector {
  static const String _backendUrlKey = 'backend_url';
  static const String _autoDetectedUrlKey = 'auto_detected_backend_url';
  
  /// Get the best backend URL automatically
  /// Tries in order: configured URL, auto-detected URL, smart defaults
  static Future<String> getBestBackendUrl({bool forceDetection = false}) async {
    if (kIsWeb) {
      return 'http://localhost:8080';
    }
    
    final prefs = await SharedPreferences.getInstance();
    final isEmulator = await _isAndroidEmulator();
    
    // 1. Check if user manually configured URL (highest priority)
    final configuredUrl = prefs.getString(_backendUrlKey);
    if (configuredUrl != null && configuredUrl.isNotEmpty && !forceDetection) {
      // If URL is HTTPS (production), always use it (don't auto-detect)
      if (configuredUrl.startsWith('https://')) {
        if (kDebugMode) {
          print('🌐 Using configured production URL: $configuredUrl');
        }
        return configuredUrl;
      }
      
      // If on physical device and URL is emulator address, ignore it
      if (!isEmulator && configuredUrl.contains('10.0.2.2')) {
        // Clear the emulator address on physical device
        await prefs.remove(_backendUrlKey);
        if (kDebugMode) {
          print('⚠️  Ignoring emulator URL (10.0.2.2) on physical device. Running auto-detection...');
        }
      } else {
        return configuredUrl;
      }
    }
    
    // 2. Check if we previously auto-detected a working URL (skip if forcing detection)
    if (!forceDetection) {
      final autoDetectedUrl = prefs.getString(_autoDetectedUrlKey);
      if (autoDetectedUrl != null && autoDetectedUrl.isNotEmpty) {
        // Don't use emulator URL on physical device
        if (!isEmulator && autoDetectedUrl.contains('10.0.2.2')) {
          await prefs.remove(_autoDetectedUrlKey);
        } else {
          // Verify it still works (quick test)
          if (await _testUrl('$autoDetectedUrl/api/auth/me', timeout: 2)) {
            return autoDetectedUrl;
          } else {
            // Previous detection is stale, clear it
            await prefs.remove(_autoDetectedUrlKey);
          }
        }
      }
    }
    
    // 3. Try to auto-detect the best URL
    return await _autoDetectBackendUrl();
  }
  
  /// Auto-detect the best backend URL by trying common patterns
  static Future<String> _autoDetectBackendUrl() async {
    final isEmulator = await _isAndroidEmulator();
    final candidateUrls = _getCandidateUrls(isEmulator);
    
    if (kDebugMode) {
      print('🔍 Auto-detecting backend URL...');
      print('📱 Device type: ${isEmulator ? "Android Emulator" : "Physical Device"}');
    }
    
    // Try each candidate URL quickly (test in parallel for speed)
    // For emulator, just test the one URL
    if (isEmulator && candidateUrls.isNotEmpty) {
      final url = candidateUrls.first;
      if (await _testUrl('$url/api/auth/me', timeout: 2)) {
        if (kDebugMode) {
          print('✅ Found working backend: $url');
        }
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_autoDetectedUrlKey, url);
        return url;
      }
    } else {
      // For physical devices, test URLs in parallel batches for speed
      // Use the health check endpoint which is faster and doesn't require auth
      const int batchSize = 30; // Test 30 URLs in parallel for faster detection
      const int maxTests = 300; // Limit total tests to avoid taking too long
      
      if (kDebugMode) {
        print('🔍 Starting network scan (testing up to $maxTests IPs)...');
      }
      
      for (int batchStart = 0; batchStart < candidateUrls.length && batchStart < maxTests; batchStart += batchSize) {
        final batchEnd = (batchStart + batchSize).clamp(0, candidateUrls.length.clamp(0, maxTests));
        final batch = candidateUrls.sublist(batchStart, batchEnd);
        
        if (kDebugMode && batchStart % 100 == 0) {
          if (kDebugMode) {
            print('  📡 Scanning IPs ${batchStart + 1}-$batchEnd...');
          }
        }
        
        // Test all URLs in batch in parallel
        final results = await Future.wait(
          batch.map((url) => _testUrl('$url/api/public/health', timeout: 1)
            .then((success) => success ? url : null)
            .catchError((_) => null)),
        );
        
        // Find first successful result
        for (final result in results) {
          if (result != null) {
            if (kDebugMode) {
              print('✅ Found working backend: $result');
              print('💾 Caching URL for future use');
            }
            
            // Save successful detection for future use
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_autoDetectedUrlKey, result);
            
            return result;
          }
        }
        
        // If we've tested a lot and found nothing, slow down a bit
        if (batchStart > 100 && batchStart % 50 == 0) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }
      
      if (kDebugMode) {
        print('⚠️  Network scan completed - no backend found');
      }
    }
    
    // No working URL found, return best default based on device type
    final defaultUrl = isEmulator 
        ? 'http://10.0.2.2:8080' 
        : _getDefaultPhysicalDeviceUrl();
    
    if (kDebugMode) {
      print('⚠️  No working backend found. Using default: $defaultUrl');
      if (!isEmulator) {
        print('💡 Tip: Configure backend URL manually in settings for physical devices');
      }
    }
    
    return defaultUrl;
  }
  
  /// Get candidate URLs to try based on device type
  /// Prioritizes common IPs first for faster detection
  static List<String> _getCandidateUrls(bool isEmulator) {
    if (isEmulator) {
      // For emulator, only try emulator-specific addresses
      return [
        'http://10.0.2.2:8080',  // Standard Android emulator
      ];
    } else {
      // For physical devices, prioritize common IPs first
      final List<String> urls = [];
      
      // PRIORITY 1: Most common IPs (tested first for speed)
      // Include your current network IP first for fastest detection
      final commonIPs = [
        // YOUR CURRENT NETWORK (10.110.1.x) - Tested first!
        '10.110.1.179', '10.110.1.1', '10.110.1.2', '10.110.1.10', '10.110.1.20',
        '10.110.1.25', '10.110.1.50', '10.110.1.100', '10.110.1.101', '10.110.1.102',
        // Common router IPs and frequently used addresses
        '192.168.1.1', '192.168.1.2', '192.168.1.10', '192.168.1.20', '192.168.1.25',
        '192.168.1.50', '192.168.1.100', '192.168.1.101', '192.168.1.102', '192.168.1.103',
        '192.168.1.104', '192.168.1.105', '192.168.1.106', '192.168.1.107', '192.168.1.108',
        '192.168.0.1', '192.168.0.2', '192.168.0.10', '192.168.0.20', '192.168.0.25',
        '192.168.0.50', '192.168.0.100', '192.168.0.101', '192.168.0.102', '192.168.0.103',
        '192.168.0.104', '192.168.0.105', '192.168.0.106', '192.168.0.107', '192.168.0.108',
        '192.168.2.1', '192.168.2.25', '192.168.2.50', '192.168.2.100',
        '192.168.3.1', '192.168.3.25', '192.168.3.50', '192.168.3.100',
      ];
      
      for (final ip in commonIPs) {
        urls.add('http://$ip:8080');
      }
      
      // PRIORITY 2: Scan common ranges more systematically (but limited)
      // Scan 192.168.1.x (most common) - focus on lower ranges first
      for (int i = 1; i <= 150; i++) {
        if (!commonIPs.contains('192.168.1.$i')) {
          urls.add('http://192.168.1.$i:8080');
        }
      }
      
      // Scan 192.168.0.x (second most common)
      for (int i = 1; i <= 150; i++) {
        if (!commonIPs.contains('192.168.0.$i')) {
          urls.add('http://192.168.0.$i:8080');
        }
      }
      
      // PRIORITY 3: Other subnets (limited scan)
      for (int i = 1; i <= 100; i++) {
        urls.add('http://192.168.2.$i:8080');
      }
      for (int i = 1; i <= 100; i++) {
        urls.add('http://192.168.3.$i:8080');
      }
      
      // PRIORITY 4: 10.x.x.x range (corporate/enterprise networks)
      // Scan 10.110.x.x (your current network)
      for (int i = 1; i <= 200; i++) {
        urls.add('http://10.110.1.$i:8080');
      }
      // Also try other common 10.x ranges
      for (int i = 1; i <= 50; i++) {
        urls.add('http://10.0.0.$i:8080');
      }
      for (int i = 1; i <= 50; i++) {
        urls.add('http://10.0.1.$i:8080');
      }
      
      return urls;
    }
  }
  
  /// Get default URL for physical devices (first IP in common range)
  static String _getDefaultPhysicalDeviceUrl() {
    return 'http://192.168.1.25:8080'; // Common default (user can still configure)
  }
  
  /// Test if a URL is reachable
  static Future<bool> _testUrl(String url, {int timeout = 2}) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(Duration(seconds: timeout));
      
      // For health endpoint, 200 means success
      // For other endpoints, any response (even 401/404) means server is reachable
      if (url.contains('/health')) {
        return response.statusCode == 200;
      }
      return response.statusCode >= 200 && response.statusCode < 500;
    } catch (e) {
      return false;
    }
  }
  
  /// Check if running on Android emulator
  static Future<bool> _isAndroidEmulator() async {
    if (kIsWeb) return false;
    
    try {
      if (Platform.isAndroid) {
        final deviceInfo = DeviceInfoPlugin();
        final androidInfo = await deviceInfo.androidInfo;
        
        // Check common emulator indicators
        final isEmulator = androidInfo.isPhysicalDevice == false ||
            androidInfo.model.contains('sdk') ||
            androidInfo.manufacturer.contains('Genymotion') ||
            androidInfo.brand.startsWith('generic') ||
            androidInfo.device.startsWith('generic');
        
        return isEmulator;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error detecting device type: $e');
      }
    }
    
    return false;
  }
  
  /// Clear auto-detected URL (force re-detection)
  static Future<void> clearAutoDetection() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_autoDetectedUrlKey);
  }
  
  /// Check if current URL is working
  static Future<bool> isCurrentUrlWorking() async {
    try {
      final url = await getBestBackendUrl();
      return await _testUrl('$url/api/auth/me', timeout: 5);
    } catch (e) {
      return false;
    }
  }
}

