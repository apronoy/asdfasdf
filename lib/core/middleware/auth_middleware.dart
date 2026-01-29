import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/storage_service.dart';
import '../routes/app_pages.dart';

/// Middleware to check authentication status before navigating to routes
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    // This will be called before navigating to any route
    return null; // Let the route proceed normally
  }

  /// Check if user is authenticated with a valid token
  static Future<bool> isAuthenticated() async {
    final storage = StorageService();
    final accessToken = await storage.getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      return false;
    }

    // Optionally: verify token validity with backend
    // For now, we assume if token exists, it's valid
    // You can add token expiration check here if needed
    return true;
  }

  /// Get the initial route based on authentication status
  static Future<String> getInitialRoute() async {
    final isAuth = await isAuthenticated();
    return isAuth ? Routes.CurvedBottomNavWidget : Routes.LOGIN;
  }
}
