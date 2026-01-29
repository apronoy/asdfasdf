# ⚡ QUICK REFERENCE - Real Device Fixes

## The Problem (In Simple Terms)

❌ **App works on Emulator but fails on Real Device**

Why?
- Emulator: "Sure, anything goes!" 🤷
- Real Device: "No! That's not secure!" 🔒

## The Root Cause

| Issue | Emulator | Real Device |
|-------|----------|------------|
| Hardcoded Local IP (10.10.13.75) | ✅ Works | ❌ Can't reach it |
| HTTP (unencrypted) | ✅ Allows | ❌ Blocks |
| Self-signed certificates | ✅ Accepts all | ❌ Validates strictly |
| WebSocket WS (unencrypted) | ✅ Works | ❌ Blocks |

## The Solution (What Changed)

### 1. Google Login URL
```
❌ BEFORE: http://10.10.13.75:8081/...
✅ AFTER:  https://ngrok-url/api/v1/accounts/google/login/
```

### 2. WebSocket
```
❌ BEFORE: ws://ngrok-url/ws/chat/
✅ AFTER:  wss://ngrok-url/ws/chat/
```

### 3. Permissions
```
❌ BEFORE: Missing CAMERA, MICROPHONE, etc.
✅ AFTER:  All permissions declared
```

### 4. Certificates
```
❌ BEFORE: Accept all certificates (insecure)
✅ AFTER:  Only accept ngrok in development
```

## Installation (2 Steps)

### Step 1: Build
```bash
cd "c:\Users\Pronoy\Pronoy's work\Z99_qadriz"
flutter build apk --release
```

### Step 2: Install
```bash
# Connect device via USB
adb install build\app\outputs\flutter-apk\app-release.apk
```

## Testing Checklist

- [ ] App opens without crashing
- [ ] Regular login works
- [ ] Google sign-in works
- [ ] Chat/WebSocket works
- [ ] File upload/download works
- [ ] No connection errors
- [ ] No certificate errors

## If Something Fails

### Check These First
```bash
# View live logs
flutter logs

# Or detailed logs
adb logcat
```

### Common Issues

| Problem | Check |
|---------|-------|
| Connection Error | Is ngrok running? `ngrok http 8081` |
| Certificate Error | Is network_security_config.xml present? |
| Login Fails | Is backend running? |
| Google Sign-in Fails | Is Firebase configured? |

## Files That Were Fixed

1. ✅ `endPoints.dart` - Added `googleLogin` endpoint
2. ✅ `login_controller.dart` - Fixed hardcoded IP
3. ✅ `api_client.dart` - Better error handling
4. ✅ `main.dart` - Safer certificate handling
5. ✅ `AndroidManifest.xml` - Added permissions
6. ✅ `Info.plist` - Added iOS permissions
7. ✅ `network_security_config.xml` - NEW file

## Before & After

### Before
```
[Device] → [http://10.10.13.75:8081] → ❌ FAILS
```

### After
```
[Device] → [https://ngrok-url] → ✅ SUCCESS
```

## Production Ready?

✅ When you see this:
- App installs successfully
- Regular login works
- Google sign-in works
- No errors in logs

⏳ Then do this:
1. Replace ngrok with production API
2. Remove development overrides
3. Test again with production URLs
4. Submit to app store

## Build Output

```
✅ APK Built: 63.6 MB
📍 Location: build\app\outputs\flutter-apk\app-release.apk
📅 Ready: January 23, 2026
```

## Need Help?

**Best Source:** Check console logs
```bash
flutter logs
# Look for [HTTP] or [ERROR] messages
```

**Second:** Check backend server
```bash
# Ensure ngrok is running
ngrok http 8081

# Ensure backend is responding
curl https://your-ngrok-url/api/v1/accounts/login/
```

**Third:** Read detailed guides in project:
- `COMPLETE_FIX_SUMMARY.md`
- `LOGIN_GOOGLE_SIGNIN_FIX.md`
- `INSTALLATION_TESTING.md`

---

**Status: 🟢 READY TO TEST ON REAL DEVICE**

Next: Install APK and test! 🚀
