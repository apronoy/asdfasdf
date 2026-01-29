# Persistent Login Implementation

## Overview
This implementation adds persistent login functionality to your Flutter application. Users who have logged in will remain authenticated even after closing and reopening the app, until their access token expires.

## How It Works

### 1. **Token Storage**
- When a user logs in successfully, both `access_token` and `refresh_token` are securely stored using `flutter_secure_storage`
- These tokens persist across app sessions
- Location: `lib/core/services/storage_service.dart`

### 2. **Authentication Check on App Startup**
- When the app launches, it starts at the **Splash Screen** (`SplashView`)
- The `SplashController` checks if valid tokens exist in secure storage
- If tokens are found, the user is automatically redirected to the home screen
- If no tokens exist, the user goes through the normal onboarding/login flow
- Location: `lib/presentation/controllers/splash_controller.dart`

### 3. **Token Validation & Refresh**
- The `AuthService` includes methods to validate tokens and refresh them when expired
- `isAuthenticated()`: Checks if the user has a valid access token
- `_tryRefreshToken()`: Attempts to refresh the access token using the refresh token
- Location: `lib/core/services/auth_service.dart`

## Key Files Modified

### 1. `lib/core/services/auth_service.dart`
Added three new methods:
- `isAuthenticated()`: Validates if user has valid tokens
- `_tryRefreshToken()`: Refreshes expired access tokens
- `getCurrentUser()`: Fetches current user profile

### 2. `lib/data/api/endPoints.dart`
Added new endpoints:
- `refreshToken`: For refreshing access tokens
- `profile`: For fetching user profile

### 3. `lib/presentation/controllers/splash_controller.dart`
Updated to check authentication status:
- `_checkAuthentication()`: Checks if tokens exist
- `_navigateNext()`: Routes user based on authentication status

### 4. `lib/core/routes/app_pages.dart`
Changed initial route from `LOGIN` to `SplashView` to enable authentication check on startup

## User Flow

### First Time User
1. App opens → Splash Screen
2. No tokens found → Language/Onboarding → Login Screen
3. User logs in → Tokens saved → Redirected to Home

### Returning User (Already Logged In)
1. App opens → Splash Screen
2. Tokens found → **Automatically redirected to Home** ✅
3. No login required!

### Logged Out User
1. User clicks Logout
2. Tokens are cleared from storage
3. User redirected to Login Screen
4. Next app launch → No tokens → Login required

## Token Expiration Handling

The implementation includes automatic token refresh:
- When an API call fails due to expired token, the app attempts to refresh it
- If refresh succeeds, the new token is saved and the request is retried
- If refresh fails, tokens are cleared and user is logged out

## Important Notes

### Backend Requirements
Make sure your backend API supports:
1. **Token Refresh Endpoint**: `POST /api/v1/accounts/token/refresh/`
   - Request body: `{"refresh": "refresh_token_here"}`
   - Response: `{"access": "new_access_token"}`

2. **Profile Endpoint**: `GET /api/v1/accounts/profile/`
   - Returns current user information
   - Requires Authorization header

### Customization

If your backend uses different endpoints, update them in:
```dart
// lib/data/api/endPoints.dart
static const String refreshToken = "your/refresh/endpoint/";
static const String profile = "your/profile/endpoint/";
```

### Security Considerations
- Tokens are stored using `flutter_secure_storage` which uses:
  - **Android**: AES encryption with Android Keystore
  - **iOS**: Keychain Services
- Never log or expose tokens in production
- Always use HTTPS for API communication

## Testing

### Test Persistent Login
1. Login to the app
2. Close the app completely (swipe away from recent apps)
3. Reopen the app
4. ✅ You should be automatically logged in and see the home screen

### Test Logout
1. Click Logout from Profile screen
2. Confirm logout
3. Close and reopen app
4. ✅ You should see the login screen

### Test Token Expiration
1. Login to the app
2. Wait for token to expire (or manually invalidate it on backend)
3. Make an API call
4. ✅ App should attempt to refresh token automatically

## Troubleshooting

### User not staying logged in
- Check if tokens are being saved correctly in `login_controller.dart`
- Verify `flutter_secure_storage` is properly configured
- Check device logs for any storage errors

### Token refresh not working
- Verify your backend refresh endpoint matches the one in `endPoints.dart`
- Check the response format from your refresh endpoint
- Ensure refresh token is being saved during login

### App crashes on startup
- Check if all imports are correct
- Verify the splash screen route is properly configured
- Look for null safety issues in the authentication check

## Future Enhancements

Consider adding:
1. **Biometric Authentication**: Add fingerprint/face ID for additional security
2. **Token Expiration Timer**: Show user when their session will expire
3. **Remember Me Option**: Let users choose whether to stay logged in
4. **Multiple Account Support**: Allow switching between multiple logged-in accounts
5. **Offline Mode**: Cache user data for offline access

## Support

If you encounter any issues:
1. Check the console logs for error messages
2. Verify your backend API is responding correctly
3. Test with a fresh app install to rule out corrupted storage
4. Check that all dependencies are up to date in `pubspec.yaml`
