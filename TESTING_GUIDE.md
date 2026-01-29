# Testing Guide - Real Device Deployment

## Pre-Testing Checklist

- [ ] All code changes have been built and tested
- [ ] Real device is connected to same network as development machine
- [ ] Real device has USB debugging enabled (Android) or is added to developer team (iOS)
- [ ] Firebase credentials are correctly configured for your project
- [ ] ngrok tunnel is running and accessible

## Android Testing

### 1. Clean Build
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### 2. Test on Real Android Device (Debug)
```bash
flutter run --debug
# Check console output for any permission or certificate errors
```

### 3. Test on Real Android Device (Release)
```bash
flutter run --release
# Release builds are what users will experience
# Test all features including:
# - Camera/image upload
# - Audio recording
# - File downloads
# - WebSocket chat connections
```

### 4. Build APK for Installation
```bash
flutter build apk --release
# APK will be at: build/app/outputs/flutter-apk/app-release.apk
```

## iOS Testing

### 1. Clean Build
```bash
flutter clean
flutter pub get
cd ios
rm -rf Pods Pod.lock
pod install --repo-update
cd ..
```

### 2. Test on Real iOS Device (Debug)
```bash
flutter run --debug
# Check console for any permission or certificate errors
```

### 3. Test on Real iOS Device (Release)
```bash
flutter run --release
# Test all features
```

### 4. Build IPA for App Store
```bash
flutter build ipa --release
# Follow Xcode/TestFlight instructions
```

## Feature Testing Checklist

### Network Features
- [ ] Login works
- [ ] Data fetching from API succeeds
- [ ] API calls have proper error handling
- [ ] WebSocket connections establish correctly
- [ ] Chat messages send and receive in real-time

### Permissions
- [ ] Camera capture works
- [ ] Microphone recording works
- [ ] File download/storage works
- [ ] Permissions are requested with proper prompts

### Device-Specific
- [ ] App runs on Android 11+
- [ ] App runs on iOS 12+
- [ ] Rotation handling works
- [ ] Background tasks work properly

## Debugging Real Device Issues

### If WebSocket Connection Fails
1. Verify ngrok is running: `ngrok http <port>`
2. Check that WSS URL is correct in endPoints.dart
3. Verify firewall/network isn't blocking connections
4. Check logcat (Android) or Console (iOS) for detailed errors

### If Certificate Errors Occur
1. Only ngrok hosts should bypass verification (development only)
2. Verify network_security_config.xml exists
3. Check AndroidManifest.xml references the config
4. For production, use proper signed certificates

### If Permissions Fail
1. Request permissions explicitly in code using permission_handler
2. Verify permissions are in AndroidManifest.xml and Info.plist
3. Grant permissions manually in device Settings if needed
4. Check logcat/Console for permission denial reasons

### If APIs Timeout
1. Increase timeout in api_client.dart if needed:
   ```dart
   connectTimeout: const Duration(seconds: 30),
   receiveTimeout: const Duration(seconds: 30),
   ```
2. Check network quality (WiFi signal strength)
3. Verify ngrok endpoint is stable
4. Check backend server logs

## Production Deployment Checklist

Before submitting to App Store/Play Store:

- [ ] Replace ngrok with production API server
- [ ] Update all API endpoints to production URLs
- [ ] Update WebSocket URL to production
- [ ] Remove/disable development certificate bypasses
- [ ] Verify all permissions are necessary and explained
- [ ] Test on multiple device models
- [ ] Test on different Android/iOS versions
- [ ] Load test with realistic network conditions
- [ ] Security audit of API calls and data storage
- [ ] Privacy policy includes all permission usage

## Common Issues & Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| "Certificate verification failed" | SSL validation failed | Verify network_security_config exists and proper for ngrok domain |
| "WebSocket connection refused" | Using ws:// instead of wss:// | Check endPoints.dart has wss:// |
| "Permission denied" | Permissions not declared | Add to AndroidManifest.xml and Info.plist |
| "Timeout" | Network too slow or API unreachable | Check ngrok is running, increase timeout value |
| "Connection refused" | API server not running | Start ngrok tunnel or backend server |

## Need Help?

If issues persist:
1. Check logcat (Android): `flutter logs`
2. Check Console (iOS): Xcode → Debug Navigator
3. Enable debug logging in api_client.dart to see all requests
4. Test API endpoint directly with curl/Postman
