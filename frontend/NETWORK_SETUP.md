# Network Setup Guide for Mobile Devices

This guide explains how to connect your Flutter app running on a physical Android device to the backend server.

## Quick Setup

### For Android Emulator
The app automatically uses `http://10.0.2.2:8080` which maps to `localhost:8080` on your computer. No configuration needed!

### For Physical Devices

1. **Find your computer's IP address:**

   **Windows:**
   ```bash
   ipconfig
   ```
   Look for "IPv4 Address" (usually `192.168.0.x` or `192.168.1.x`)

   **Mac/Linux:**
   ```bash
   ifconfig    # Mac
   ip addr     # Linux
   ```
   Look for "inet" address under your active network interface

2. **Ensure backend is running:**
   ```bash
   cd backend
   mvn spring-boot:run
   ```

3. **Configure the app:**
   - The app will try to connect automatically
   - If connection fails, you can set the backend URL programmatically:
   
   ```dart
   import 'package:careerfit_frontend/utils/network_config.dart';
   
   // Set your computer's IP address
   await NetworkConfig.setBackendUrl('http://192.168.0.106:8080');
   ```

4. **Important:**
   - Your phone and computer must be on the **same Wi-Fi network**
   - Make sure your firewall allows connections on port 8080
   - The backend CORS is configured to allow all origins for development

## Troubleshooting

### Connection Refused
- Verify backend is running: `curl http://localhost:8080/api/auth/signin`
- Check firewall settings
- Ensure phone and computer are on same network

### CORS Errors
- Backend CORS is already configured to allow all origins
- If issues persist, check `backend/src/main/java/com/careerfit/security/WebSecurityConfig.java`

### Can't Find IP Address
- Make sure you're connected to Wi-Fi (not mobile data)
- Try disconnecting and reconnecting to Wi-Fi
- Check router admin panel for connected devices

## Default Configuration

- **Web**: `http://localhost:8080/api`
- **Android Emulator**: `http://10.0.2.2:8080/api`
- **Physical Device**: Configurable via `NetworkConfig.setBackendUrl()`

## API Service

The `ApiService` class automatically uses the configured backend URL. All API calls will use the correct endpoint based on your configuration.


