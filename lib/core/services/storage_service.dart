import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyFirstName = 'first_name';
  static const String keyLastName = 'last_name';
  static const String keyUserName = 'user_name';
  static const String keyUserAvatar = 'user_avatar';
  static const String keyUserCredits = 'user_credits';
  static const String keyIsSubscribed = 'is_subscribed';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: keyAccessToken, value: accessToken);
    await _storage.write(key: keyRefreshToken, value: refreshToken);
  }

  Future<void> saveUserData({
    required int userId,
    required String email,
    String? firstName,
    String? lastName,
    String? userName,
    String? avatarUrl,
    int? credits,
    bool? isSubscribed,
  }) async {
    await _storage.write(key: keyUserId, value: userId.toString());
    await _storage.write(key: keyUserEmail, value: email);

    if (firstName != null)
      await _storage.write(key: keyFirstName, value: firstName);
    if (lastName != null)
      await _storage.write(key: keyLastName, value: lastName);
    if (userName != null)
      await _storage.write(key: keyUserName, value: userName);
    if (avatarUrl != null)
      await _storage.write(key: keyUserAvatar, value: avatarUrl);
    if (credits != null)
      await _storage.write(key: keyUserCredits, value: credits.toString());
    if (isSubscribed != null)
      await _storage.write(
        key: keyIsSubscribed,
        value: isSubscribed.toString(),
      );
  }

  Future<String?> getUserId() async {
    return await _storage.read(key: keyUserId);
  }

  Future<String?> getUserEmail() async {
    return await _storage.read(key: keyUserEmail);
  }

  Future<String?> getFirstName() async =>
      await _storage.read(key: keyFirstName);
  Future<String?> getLastName() async => await _storage.read(key: keyLastName);
  Future<String?> getUserName() async => await _storage.read(key: keyUserName);
  Future<String?> getUserAvatar() async =>
      await _storage.read(key: keyUserAvatar);
  Future<String?> getUserCredits() async =>
      await _storage.read(key: keyUserCredits);
  Future<String?> getIsSubscribed() async =>
      await _storage.read(key: keyIsSubscribed);

  Future<String?> getAccessToken() async {
    return await _storage.read(key: keyAccessToken);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: keyRefreshToken);
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: keyAccessToken);
    await _storage.delete(key: keyRefreshToken);
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  // Generic helpers for small app settings
  Future<void> writeString(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> readString(String key) async {
    return await _storage.read(key: key);
  }

  Future<void> writeBool(String key, bool value) async {
    await _storage.write(key: key, value: value ? 'true' : 'false');
  }

  Future<bool?> readBool(String key) async {
    final val = await _storage.read(key: key);
    if (val == null) return null;
    return val.toLowerCase() == 'true';
  }
}
