# Installation & Testing Guide - Real Device

## ✅ Build Completed Successfully!

**APK Location:** `build/app/outputs/flutter-apk/app-release.apk`
**File Size:** 63.6 MB

## Installation on Real Android Device

### Method 1: Using ADB (Android Debug Bridge)

```bash
# Connect device via USB and enable USB debugging

# List connected devices
adb devices

# Install APK
adb install build\app\outputs\flutter-apk\app-release.apk

# Or uninstall first if already installed
adb uninstall com.example.tinyapp
adb install build\app\outputs\flutter-apk\app-release.apk
```

### Method 2: Using Flutter

```bash
# Ensure device is connected
flutter devices

# Install using flutter
flutter install --release
```

### Method 3: Direct File Transfer

1. Copy `build/app/outputs/flutter-apk/app-release.apk` to your device
2. Open file manager on device
3. Tap the APK file to install
4. Grant permission to install from unknown source if prompted

## Pre-Testing Checklist

Before testing, ensure:

- [ ] Real Android device is connected
- [ ] Device has internet connection (WiFi or mobile data)
- [ ] Ngrok tunnel is running: `ngrok http 8081`
- [ ] Backend server is running
- [ ] Device has 100+ MB free storage
- [ ] Device is on Android 11 or later
- [ ] USB debugging is enabled (for ADB method)

## Testing Scenarios

### Test 1: App Startup
- [ ] App launches without crashing
- [ ] Splash screen appears
- [ ] Navigates to login screen

### Test 2: Regular Login
**Steps:**
1. Tap "Log in" button
2. Enter test credentials:
   - Email: `test@example.com` (or your test account)
   - Password: `your-password`
3. Tap login button

**Expected Results:**
- ✅ No connection errors
- ✅ Login successful message appears
- ✅ Redirected to home screen
- ✅ User data loads (name, credits visible)

### Test 3: Google Sign-in
**Steps:**
1. Tap "Sign in with Google" button
2. Select Google account from list
3. Grant permissions if prompted

**Expected Results:**
- ✅ Google account selection dialog opens
- ✅ No "Connection Error" or certificate errors
- ✅ App syncs with backend
- ✅ Redirected to home screen
- ✅ User profile shows Google account name

### Test 4: Chat/WebSocket
**Steps:**
1. Login successfully
2. Navigate to Chat section
3. Select an AI model
4. Type a message and send

**Expected Results:**
- ✅ WebSocket connection established
- ✅ Message sends successfully
- ✅ Response appears
- ✅ No timeout or connection errors

### Test 5: File Operations
**Steps:**
1. Go to any feature that uploads files (image, video, etc.)
2. Upload a file

**Expected Results:**
- ✅ File upload works
- ✅ No "Permission denied" errors
- ✅ Upload completes successfully

### Test 6: Network Conditions
**Steps:**
1. Toggle WiFi on/off during operation
2. Switch between WiFi and mobile data
3. Move to area with poor signal

**Expected Results:**
- ✅ App handles network changes gracefully
- ✅ Shows appropriate error messages
- ✅ Retries automatically
- ✅ No crashes

## Viewing Logs on Real Device

### Using Flutter Logs
```bash
# While app is running, view live logs
flutter logs

# Look for:
# [HTTP] - Network requests
# [ERROR] - Error messages
# DEBUG: - Custom debug messages
```

### Using ADB Logcat
```bash
# View real-time device logs
adb logcat

# Filter for your app
adb logcat | findstr "tinyapp"

# Or save to file
adb logcat > logs.txt
```

### Important Error Messages to Watch For

| Message | Meaning | Solution |
|---------|---------|----------|
| `Connection timeout` | Network too slow or server down | Check ngrok, wait longer, try again |
| `Certificate validation failed` | SSL issue | Ensure network security config installed |
| `404 or Server Error` | Wrong endpoint or backend error | Check ngrok URL, backend logs |
| `No internet connection` | Device not connected | Check WiFi/mobile data |
| `Permission denied` | App needs permission | Grant permission in device settings |

## Troubleshooting Common Issues

### Issue: App crashes on startup
**Solution:**
- Check logcat: `adb logcat | findstr "tinyapp"`
- Look for error stack trace
- Verify all files are properly updated

### Issue: Login fails with network error
**Solution:**
```bash
# Check if ngrok is running
# Check if backend is running
# Check device internet connection
adb shell ping google.com

# Verify correct URL in endPoints.dart
```

### Issue: Google Sign-in doesn't work
**Solution:**
- Check Firebase configuration
- Verify google-services.json is included
- Check Google APIs are enabled in Firebase console
- Verify credentials in backend

### Issue: WebSocket connection fails
**Solution:**
- Check WSS endpoint in endPoints.dart (should be `wss://`)
- Verify ngrok is running with websocket support
- Check firewall isn't blocking websocket

### Issue: "Certificate validation failed"
**Solution:**
- Verify `network_security_config.xml` exists
- Check AndroidManifest references it: `android:networkSecurityConfig="@xml/network_security_config"`
- Verify you're using HTTPS

## Uninstalling for Fresh Test

```bash
# Uninstall app from device
adb uninstall com.example.tinyapp

# Clean flutter project
flutter clean

# Build fresh APK
flutter build apk --release

# Install fresh APK
flutter install --release
```

## Performance Testing

### Monitor App Performance
```bash
# Check memory usage
adb shell dumpsys meminfo com.example.tinyapp

# Check CPU usage
adb shell dumpsys cpuinfo

# Check battery usage
adb shell dumpsys batterystats
```

### Network Performance Testing
```bash
# Test ngrok connectivity from device
# (use device terminal or adb shell)
curl -v https://overrigged-botanically-lila.ngrok-free.dev/api/v1/accounts/login/
```

## Post-Testing Verification

After all tests pass:

- [ ] App installs without errors
- [ ] Regular login works
- [ ] Google sign-in works
- [ ] WebSocket connections work
- [ ] Chat/messaging works
- [ ] File uploads/downloads work
- [ ] Permissions are granted properly
- [ ] No crashes or exceptions
- [ ] Error messages are helpful
- [ ] App is responsive on poor network

## Ready for Production?

If all tests pass successfully:
1. ✅ Build passes
2. ✅ Installs on real device
3. ✅ All features work
4. ✅ No crashes
5. ✅ Error handling is good

**Next Steps:**
- Switch from ngrok to production API
- Remove development overrides
- Update endPoints.dart with production URLs
- Test again with production URLs
- Submit to Play Store/App Store

## Support Information

If you encounter issues:

1. **Check Logs First:**
   ```bash
   adb logcat > debug_logs.txt
   ```

2. **Test Backend Directly:**
   ```bash
   curl -X POST https://ngrok-url/api/v1/accounts/login/ \
     -H "Content-Type: application/json" \
     -d '{"email":"test@example.com","password":"password"}'
   ```

3. **Verify Configuration:**
   - Check endPoints.dart
   - Check AndroidManifest.xml
   - Check network_security_config.xml
   - Check firebase_options.dart

