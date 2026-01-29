import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:Z99/theams/app_color.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../core/services/auth_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/api/endPoints.dart';
import '../../pages/common/main_base/bottom_nav_bar.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../user_controller.dart';

class LoginController extends GetxController {
  final AuthService _authService = AuthService();

  var isLoading = false.obs;

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  void login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        "Error",
        "Email and password are required",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    final result = await _authService.login(
      emailController.text.trim(),
      passwordController.text.trim(),
    );
    isLoading.value = false;

    if (result.success) {
      emailController.clear();
      passwordController.clear();
      final user = result.data!.user;

      final storage = StorageService();
      await storage.saveTokens(
        accessToken: result.data!.accessToken,
        refreshToken: result.data!.refreshToken,
      );
      await storage.saveUserData(
        userId: user.userId,
        email: user.email,
        firstName: user.firstName,
        lastName: user.lastName,
        userName: user.username,
        // user.avatar not shown in view_file but might exist? Safely omit or check model.
        credits: user.creditsBalance.toInt(),
        isSubscribed: user.isSubscribed,
      );

      String welcomeName = user.username;
      if ((user.firstName?.isNotEmpty ?? false) ||
          (user.lastName?.isNotEmpty ?? false)) {
        welcomeName = "${user.firstName ?? ""} ${user.lastName ?? ""}".trim();
      }

      Get.snackbar(
        "Success",
        "Welcome $welcomeName",
        backgroundColor: AppColor.greenColor,
        colorText: AppColor.whiteColor,
      );

      // Update local UserController immediately from login data
      final userController = Get.find<UserController>();
      userController.userId.value = user.userId;
      userController.firebaseUid.value = ""; // Clear for non-firebase login
      userController.userName.value = user.username;
      userController.userEmail.value = user.email;
      userController.isSubscribed.value = user.isSubscribed;
      userController.credits.value = user.creditsBalance.toInt();
      userController.firstName.value = user.firstName ?? "";
      userController.lastName.value = user.lastName ?? "";

      // Fetch full profile in background to be safe
      userController.fetchUserProfile();

      Get.off(() => CurvedNavWrapper());
    } else {
      Get.snackbar(
        "Login Failed",
        result.message ?? "Something went wrong",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // helper to safely parse id from backend (int or string) into int
  int _parseId(dynamic id) {
    if (id == null) return 0;
    if (id is int) return id;
    if (id is String) return int.tryParse(id) ?? 0;
    if (id is double) return id.toInt();
    return 0;
  }

  void googleLoginFirebase() async {
    isLoading.value = true;
    final GoogleSignIn googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
    );
    try {
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        // user cancelled
        Get.snackbar("Cancelled", "Google sign-in cancelled by user");
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      String? idToken = googleAuth.idToken;
      if (idToken == null || idToken.isEmpty) {
        // fallback to accessToken but warn — many backends need id_token (JWT)
        idToken = googleAuth.accessToken;
        print(
          "DEBUG: idToken missing, falling back to accessToken (may fail on backend).",
        );
      }

      if (idToken == null || idToken.isEmpty) {
        Get.snackbar(
          "Login Failed",
          "Missing Google authentication tokens",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        await googleSignIn.signOut();
        return;
      }

      // Sign in to Firebase (keep local Firebase state in sync)
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        Get.snackbar(
          "Login Failed",
          "Unable to sign in with Firebase",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        await googleSignIn.signOut();
        return;
      }

      // POST id_token to backend endpoint using ApiEndpoints
      final String googleLoginUrl =
          ApiEndpoints.baseUrl + ApiEndpoints.googleLogin;
      print("DEBUG: Google login URL: $googleLoginUrl");
      print("DEBUG: Using ID Token: ${idToken.substring(0, 20)}...");

      http.Response resp;
      try {
        resp = await http
            .post(
              Uri.parse(googleLoginUrl),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'token': idToken}),
            )
            .timeout(
              const Duration(seconds: 30),
              onTimeout: () {
                throw TimeoutException(
                  'Google login request timed out after 30 seconds',
                );
              },
            );
      } catch (e) {
        print("DEBUG: Google login HTTP error: $e");
        await FirebaseAuth.instance.signOut();
        await googleSignIn.signOut();
        Get.snackbar(
          "Connection Error",
          "Failed to connect to server: ${e.toString()}",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        isLoading.value = false;
        return;
      }

      // if backend expects "id_token" key, retry once with that key
      if (resp.statusCode != 200 && (resp.body.isNotEmpty)) {
        print("DEBUG: First attempt failed: ${resp.statusCode} - ${resp.body}");
        try {
          final decoded = jsonDecode(resp.body);
          // quick heuristic: if backend message suggests id_token, retry
          final String bodyStr = decoded.toString().toLowerCase();
          if (!bodyStr.contains('access') && idToken.isNotEmpty) {
            final retry = await http
                .post(
                  Uri.parse(googleLoginUrl),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode({'id_token': idToken}),
                )
                .timeout(
                  const Duration(seconds: 30),
                  onTimeout: () {
                    throw TimeoutException('Google login retry timed out');
                  },
                );
            print(
              "DEBUG: Retry with 'id_token' returned: ${retry.statusCode} - ${retry.body}",
            );
            resp = retry;
          }
        } catch (_) {
          // ignore JSON decode errors, keep original resp
        }
      } else {
        print(
          "DEBUG: First attempt response: ${resp.statusCode} - ${resp.body}",
        );
      }

      if (resp.statusCode != 200) {
        // backend failed - cleanup firebase/google sign-in
        await FirebaseAuth.instance.signOut();
        await googleSignIn.signOut();

        String msg = 'Could not sync with account';
        try {
          final body = jsonDecode(resp.body);
          if (body is Map) {
            if (body['detail'] != null)
              msg = body['detail'].toString();
            else if (body['message'] != null)
              msg = body['message'].toString();
            else if (body['error'] != null)
              msg = body['error'].toString();
            else
              msg = body.toString();
          } else {
            msg = resp.body;
          }
        } catch (_) {
          msg = 'Server returned ${resp.statusCode}';
        }

        Get.snackbar(
          "Login Failed",
          msg,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      final Map<String, dynamic> body = jsonDecode(resp.body);
      final String access = body['access'] ?? '';
      final String refresh = body['refresh'] ?? '';
      final Map<String, dynamic> userJson = body['user'] ?? {};

      // parse backend id as int
      final int parsedId = _parseId(userJson['id']);
      print('parsed id : $parsedId');
      print('this is userjson data: $userJson');

      // persist tokens & user data
      final storage = StorageService();
      await storage.saveTokens(accessToken: access, refreshToken: refresh);
      final bool isSubscribed =
          (userJson['subscription'] == true ||
              userJson['is_subscribed'] == true ||
              userJson['subscribed'] == true) ||
          (body['subscription'] == true ||
              body['is_subscribed'] == true ||
              body['subscribed'] == true);

      final rawCredits =
          userJson['credits_balance'] ??
          userJson['credits'] ??
          body['credits_balance'] ??
          body['credits'] ??
          0;
      final int creditsVal =
          double.tryParse(rawCredits.toString())?.toInt() ?? 0;

      String firstName = "";
      String lastName = "";
      if (firebaseUser.displayName != null &&
          firebaseUser.displayName!.trim().isNotEmpty) {
        List<String> parts = firebaseUser.displayName!.trim().split(
          RegExp(r'\s+'),
        );
        firstName = parts.isNotEmpty ? parts[0] : "";
        lastName = parts.length > 1 ? parts.sublist(1).join(" ") : "";
      }
      firstName = (userJson['first_name'] ?? firstName) ?? "";
      lastName = (userJson['last_name'] ?? lastName) ?? "";

      await storage.saveUserData(
        userId: parsedId,
        email: (userJson['email'] ?? firebaseUser.email) ?? '',
        firstName: firstName,
        lastName: lastName,
        userName: (userJson['username'] ?? firebaseUser.displayName ?? '')
            .toString(),
        credits: creditsVal,
        isSubscribed: isSubscribed,
      );

      // update local user controller
      final userController = Get.find<UserController>();
      userController.userId.value = parsedId;
      userController.firebaseUid.value = firebaseUser.uid;
      userController.userName.value =
          (userJson['username'] ?? firebaseUser.displayName ?? '').toString();
      userController.userEmail.value =
          (userJson['email'] ?? firebaseUser.email ?? '').toString();
      userController.isSubscribed.value = isSubscribed;
      userController.credits.value = creditsVal;
      userController.firstName.value = firstName;
      userController.lastName.value = lastName;

      userController.fetchUserProfile();

      Get.snackbar(
        "Login Success",
        "Welcome ${userController.userName.value}",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAll(() => CurvedNavWrapper());
    } on FirebaseAuthException catch (e) {
      print("DEBUG: FirebaseAuthException: ${e.code} - ${e.message}");
      Get.snackbar(
        "Login Failed",
        e.message ?? "Firebase Auth failed",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } on SocketException {
      Get.snackbar(
        "No Internet",
        "Please check your connection",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } catch (e) {
      print("Google Firebase Login Error: $e");
      Get.snackbar(
        "Error",
        "Login failed: $e",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
