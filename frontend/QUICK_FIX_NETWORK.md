# Quick Fix: Phone Cannot Connect to Server

## Problem
Your phone shows "network error" when trying to connect to the backend server.

## Quick Solution (3 Steps)

### Step 1: Find Your Computer's IP Address

**On Windows:**
1. Open Command Prompt (Press `Win + R`, type `cmd`, press Enter)
2. Type: `ipconfig`
3. Look for "IPv4 Address" under your Wi-Fi adapter
4. It will look like: `192.168.0.106` or `192.168.1.105`

**On Mac/Linux:**
```bash
ifconfig    # Mac
ip addr     # Linux
```
Look for "inet" address (usually starts with 192.168.x.x)

### Step 2: Configure in the App

1. Open the CareerFit app on your phone
2. Go to **Profile** (bottom navigation)
3. Scroll down to **"Network Settings"** section
4. Tap **"Backend Configuration"**
5. Enter your computer's IP address in this format:
   ```
   http://YOUR_IP:8080
   ```
   Example: `http://192.168.0.106:8080`
6. Tap **"Test Connection"** to verify
7. Tap **"Save Configuration"**

### Step 3: Ensure Backend is Running

On your computer, make sure the backend server is running:

```bash
cd backend
mvn spring-boot:run
```

You should see:
```
Started CareerPathwayApplication in X.XXX seconds
```

## Important Checklist

✅ **Phone and computer are on the same Wi-Fi network** (not mobile data!)  
✅ **Backend server is running** on port 8080  
✅ **Firewall allows connections** on port 8080  
✅ **IP address is correct** (check with `ipconfig` again if needed)

## Troubleshooting

### Still Getting Network Error?

1. **Check Wi-Fi Connection:**
   - Make sure your phone is connected to Wi-Fi (not mobile data)
   - Make sure your computer is on the same Wi-Fi network

2. **Test Backend on Computer:**
   ```bash
   curl http://localhost:8080/api/auth/signin
   ```
   If this works, backend is running correctly.

3. **Check Firewall:**
   - Windows: Allow port 8080 in Windows Firewall
   - Make sure your antivirus isn't blocking the connection

4. **Try Different IP:**
   - Your IP might have changed
   - Run `ipconfig` again to get the current IP
   - Update the backend URL in the app

5. **Restart Backend:**
   - Stop the backend (Ctrl+C)
   - Start it again: `mvn spring-boot:run`

## Alternative: Use ADB Port Forwarding (Advanced)

If you're using Android and have ADB installed:

```bash
adb reverse tcp:8080 tcp:8080
```

Then use `http://localhost:8080` in the app (this only works for Android with ADB).

## Need More Help?

Check the detailed guide: `frontend/NETWORK_SETUP.md`


