// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../utils/network_config.dart';

/// Screen to configure backend server URL for physical devices
class BackendConfigScreen extends StatefulWidget {
  const BackendConfigScreen({super.key});

  @override
  State<BackendConfigScreen> createState() => _BackendConfigScreenState();
}

class _BackendConfigScreenState extends State<BackendConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  bool _isLoading = false;
  String? _currentUrl;
  String? _testResult;

  @override
  void initState() {
    super.initState();
    _loadCurrentUrl();
  }

  Future<void> _loadCurrentUrl() async {
    // Get user-configured URL or use smart detection to find the best URL
    final configuredUrl = await NetworkConfig.getBackendUrl();
    if (configuredUrl != null && configuredUrl.isNotEmpty) {
      // User has manually configured a URL
      setState(() {
        _currentUrl = configuredUrl;
        _urlController.text = configuredUrl;
      });
    } else {
      // Use smart detection to find the best URL automatically
      // This will try to auto-detect the correct URL for the device
      final detectedUrl = await NetworkConfig.getEffectiveBackendUrl();
      setState(() {
        _currentUrl = detectedUrl;
        _urlController.text = detectedUrl;
      });
    }
  }

  Future<void> _testConnection() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _testResult = null;
    });

    try {
      final url = _urlController.text.trim();
      final cleanUrl = url.endsWith('/api') ? url.substring(0, url.length - 4) : url;
      await NetworkConfig.setBackendUrl(cleanUrl);
      
      // Test connection using the public health check endpoint
      final testUrl = url.endsWith('/api') ? url : '$url/api';
      final testEndpoint = '$testUrl/public/health'; // Public health check endpoint
      
      try {
        final stopwatch = Stopwatch()..start();
        final response = await http.get(
          Uri.parse(testEndpoint),
          headers: {'Content-Type': 'application/json'},
        ).timeout(
          const Duration(seconds: 8),
          onTimeout: () {
            throw Exception('Connection timed out after 8 seconds.\n\nTroubleshooting steps:\n1. ✅ Restart backend: cd backend && mvn spring-boot:run\n2. ✅ Run setup_firewall.bat as Administrator\n3. ✅ Verify IP address is correct (run ipconfig)\n4. ✅ Check phone and laptop are on same Wi-Fi\n5. ✅ Try disabling antivirus temporarily\n6. ✅ Check Windows Firewall allows port 8080');
          },
        );
        stopwatch.stop();
        
        if (response.statusCode == 200) {
          final responseBody = jsonDecode(response.body);
          setState(() {
            _testResult = '✅ Connection successful!\n\nServer responded in ${stopwatch.elapsedMilliseconds}ms\nStatus: ${responseBody['status']}\nMessage: ${responseBody['message']}';
            _currentUrl = cleanUrl;
          });
        } else {
          setState(() {
            _testResult = '⚠️ Server responded but with status ${response.statusCode}\n\nThis usually means:\n- Backend is running but may have configuration issues\n- Try restarting the backend server';
            _currentUrl = cleanUrl;
          });
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Connection successful! Backend URL saved.'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        final errorMsg = e.toString();
        String helpfulMsg;
        
        // Check if using emulator address
        if (url.contains('10.0.2.2')) {
          helpfulMsg = '⚠️ 10.0.2.2 only works on Android emulators!\n\nFor physical devices, you must use your computer\'s IP address:\n\n1. Find your IP:\n   Windows: Open CMD → ipconfig\n   Mac/Linux: Open Terminal → ifconfig\n\n2. Look for IPv4 Address (e.g., 192.168.0.106)\n\n3. Enter: http://YOUR_IP:8080\n   Example: http://192.168.0.106:8080\n\n4. Make sure backend is running:\n   cd backend && mvn spring-boot:run';
        } else if (errorMsg.contains('timeout') || errorMsg.contains('Timeout')) {
          helpfulMsg = '⏱️ Connection timed out!\n\n🔧 Step-by-step fix:\n\n1. ✅ RESTART BACKEND (IMPORTANT!)\n   Stop current backend (Ctrl+C)\n   Then: cd backend && mvn spring-boot:run\n   Wait for "Started CareerPathwayApplication"\n\n2. ✅ RUN FIREWALL SCRIPT\n   Right-click setup_firewall.bat\n   Select "Run as administrator"\n   OR manually allow port 8080 in Windows Firewall\n\n3. ✅ VERIFY IP ADDRESS\n   Run: ipconfig\n   Look for "IPv4 Address" under your Wi-Fi adapter\n   Make sure URL matches: http://YOUR_IP:8080\n\n4. ✅ CHECK NETWORK\n   Phone and laptop must be on SAME Wi-Fi\n   Try disconnecting and reconnecting both devices\n\n5. ✅ TEST FROM LAPTOP\n   Run: test_backend_connection.bat\n   This will verify backend is accessible\n\n6. ✅ TEMPORARILY DISABLE ANTIVIRUS\n   Some antivirus software blocks local connections\n   Try disabling it temporarily to test\n\n7. ✅ CHECK BACKEND CONSOLE\n   Look for errors in the backend terminal\n   Should see: "Tomcat started on port(s): 8080"';
        } else if (errorMsg.contains('SocketException') || 
                   errorMsg.contains('Failed host lookup') ||
                   errorMsg.contains('Connection refused')) {
          helpfulMsg = 'Cannot connect to server. Please check:\n\n1. ✅ Backend server is running\n   Run: cd backend && mvn spring-boot:run\n\n2. ✅ URL is correct\n   Format: http://YOUR_IP:8080\n   Example: http://192.168.0.106:8080\n\n3. ✅ Phone and computer are on same Wi-Fi\n\n4. ✅ You are NOT using 10.0.2.2 on a physical device\n\nError details: ${errorMsg.split('\n').first}';
        } else {
          helpfulMsg = 'Connection failed: $errorMsg';
        }
        
        setState(() {
          _testResult = helpfulMsg;
          _currentUrl = cleanUrl;
        });
      }
    } catch (e) {
      setState(() {
        _testResult = 'Connection failed: ${e.toString()}';
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection test failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveUrl() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final url = _urlController.text.trim();
      await NetworkConfig.setBackendUrl(url);
      
      setState(() {
        _currentUrl = url;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backend URL saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _resetToDefault() async {
    // Reset to smart-detected URL (will auto-detect best URL for device)
    final detectedUrl = await NetworkConfig.getEffectiveBackendUrl();
    setState(() {
      _urlController.text = detectedUrl;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backend Configuration'),
        actions: [
          if (_currentUrl != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadCurrentUrl,
              tooltip: 'Reload current URL',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Instructions Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Setup Instructions',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionStep(
                        '1',
                        'Find your computer\'s IP address:',
                        'Windows: Open Command Prompt and type "ipconfig"\n'
                        'Look for "IPv4 Address" (e.g., 192.168.0.106)',
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionStep(
                        '2',
                        'Configure firewall (Windows):',
                        'Run setup_firewall.bat as Administrator\n'
                        'OR manually allow port 8080 in Windows Firewall',
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionStep(
                        '3',
                        'Ensure backend is running:',
                        'cd backend && mvn spring-boot:run',
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionStep(
                        '4',
                        'Enter the URL below:',
                        'Format: http://YOUR_IP:8080\n'
                        'Example: http://192.168.0.106:8080',
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark 
                            ? Colors.orange.withOpacity(0.2)
                            : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.orange.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, 
                              color: Colors.orange, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Important: Your phone and computer must be on the same Wi-Fi network!',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.orange[200] : Colors.orange[900],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark 
                            ? Colors.red.withOpacity(0.2)
                            : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.security, 
                                  color: Colors.red, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Firewall Configuration Required!',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.red[200] : Colors.red[900],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Windows: Run setup_firewall.bat as Administrator\n'
                              'OR go to Windows Firewall → Inbound Rules → New Rule → Port → TCP → 8080 → Allow',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.red[300] : Colors.red[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Current URL Display
              if (_currentUrl != null) ...[
                Text(
                  'Current Backend URL:',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark 
                      ? Colors.green.withOpacity(0.2)
                      : Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.green.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    _currentUrl!,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.green[700],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              // URL Input
              TextFormField(
                controller: _urlController,
                decoration: InputDecoration(
                  labelText: 'Backend Server URL',
                  hintText: 'http://192.168.0.106:8080',
                  prefixIcon: const Icon(Icons.link),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _resetToDefault,
                    tooltip: 'Reset to default',
                  ),
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a backend URL';
                  }
                  if (!NetworkConfig.isValidUrl(value.trim())) {
                    return 'Please enter a valid URL (e.g., http://192.168.0.106:8080)';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Test Connection Button
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _testConnection,
                icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.wifi_protected_setup),
                label: Text(_isLoading ? 'Testing...' : 'Test Connection'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              
              const SizedBox(height: 8),
              
              // Save Button
              ElevatedButton.icon(
                onPressed: _saveUrl,
                icon: const Icon(Icons.save),
                label: const Text('Save Configuration'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
              
              // Test Result
              if (_testResult != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _testResult!.contains('successful')
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _testResult!.contains('successful')
                        ? Colors.green.withOpacity(0.3)
                        : Colors.red.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _testResult!.contains('successful')
                          ? Icons.check_circle
                          : Icons.error,
                        color: _testResult!.contains('successful')
                          ? Colors.green
                          : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _testResult!,
                          style: TextStyle(
                            color: _testResult!.contains('successful')
                              ? Colors.green[700]
                              : Colors.red[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionStep(String number, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

