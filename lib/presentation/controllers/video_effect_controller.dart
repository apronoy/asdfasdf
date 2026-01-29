import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/websocket_service.dart';
import '../../data/api/endPoints.dart';
import '../pages/common/Coin/insufficient_credits_sheet.dart';
import '../pages/common/Coin/limit_exhausted_sheet.dart';
import 'user_controller.dart';

class VideoEffectController extends GetxController {
  var selectedImage = Rxn<File>();
  var selectedResolution = '540p'.obs;
  var selectedDuration = '5s'.obs;

  final List<String> availableEffects = [
    "Baby Arrived",
    "Bald Swipe",
    "Bikini Up",
    "BOOM DROP",
    "Creepy Devil Smile",
    "Dishes Served",
    "Dragon Evoker",
    "Dust Me Away",
    "Earth Zoom Challenge",
    "Eye Zoom Challenge",
    "Fin-tastic Mermaid",
    "Ghostface Terror",
    "Holy Wings",
    "Hug Your Love",
    "Huge Cutie",
    "Kiss",
    "Kiss Me to Heaven",
    "Liquid Metal",
    "360° Microwave",
    "My Boyfriendsssss",
    "My Girlfriendssss",
    "Ocean ad",
    "Package Explosion",
    "Drunk Pole Dance",
    "Punch Face",
    "Sharksnap",
    "Skeletal Bae",
    "Summoning succubus",
    "Supermarket AD",
    "Thunder God",
    "Lionfish Venomous",
    "Warmth of Jesus",
    "Werewolf Rage",
    "Who’s Arrested?",
    "Zombie Mode",
  ];
  late RxString selectedEffect;

  var isGenerating = false.obs;
  final TextEditingController negativePromptController =
      TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final AuthService _authService = AuthService();
  final ChatWebSocketService wsService = ChatWebSocketService();

  int modelId = 0;
  int requiredCredits = 20; // Default, will be updated from arguments
  var sessionId = RxnInt();
  Completer<void>? _generationCompleter;

  @override
  void onInit() {
    super.onInit();
    selectedEffect = availableEffects.first.obs;
    if (Get.arguments != null) {
      if (Get.arguments['modelId'] != null) {
        modelId = int.tryParse(Get.arguments['modelId'].toString()) ?? 0;
      }
      if (Get.arguments['baseCost'] != null) {
        requiredCredits =
            int.tryParse(Get.arguments['baseCost'].toString()) ?? 20;
      }
    }
    _startSession();
  }

  @override
  void onClose() {
    negativePromptController.dispose();
    wsService.disconnect();
    super.onClose();
  }

  Future<void> _startSession() async {
    if (modelId == 0) return;

    final result = await _authService.createChatSession(
      modelId: modelId,
      sessionType: "video_effect",
    );

    if (result.success && result.data != null) {
      sessionId.value = result.data!['id'];
      _connectWebSocket();
    } else {
      print("Failed to create session: ${result.message}");
    }
  }

  Future<void> _connectWebSocket() async {
    if (sessionId.value == null) return;

    final storage = StorageService();
    final token = await storage.getAccessToken();

    if (token == null) return;

    final wsUrl = "${ApiEndpoints.wsBaseUrl}${sessionId.value}/?token=$token";

    wsService.connect(
      wsUrl,
      onMessage: _handleWsMessage,
      onError: (err) {
        print("WS Error: $err");
        if (_generationCompleter != null &&
            !_generationCompleter!.isCompleted) {
          _generationCompleter!.completeError("Connection failed: $err");
        }
      },
    );
  }

  void _handleWsMessage(dynamic data) {
    if (_generationCompleter != null && !_generationCompleter!.isCompleted) {
      if (data is Map) {
        if (data['type'] == 'error' ||
            data['status'] == 'failed' ||
            data['code'] == 400 ||
            data.containsKey('error')) {
          String errorMsg =
              data['message'] ??
              data['error'] ??
              data['detail'] ??
              "Unknown error";

          // Parse nested JSON error if present
          if (errorMsg.toString().contains('"message":')) {
            try {
              final match = RegExp(
                r'"message":"([^"]+)"',
              ).firstMatch(errorMsg.toString());
              if (match != null) errorMsg = match.group(1)!;
            } catch (_) {}
          }

          final String lowerErr = errorMsg.toString().toLowerCase();
          if (lowerErr.contains("insufficient") ||
              lowerErr.contains("enough") ||
              lowerErr.contains("fund") ||
              lowerErr.contains("coin")) {
            isGenerating.value = false; // Add this to be safe
            Get.bottomSheet(
              const InsufficientCreditsSheet(),
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
            );
            if (_generationCompleter != null &&
                !_generationCompleter!.isCompleted) {
              _generationCompleter!.complete();
            }
            return;
          } else if (lowerErr.contains("limit") ||
              lowerErr.contains("balance") ||
              lowerErr.contains("credit")) {
            isGenerating.value = false;
            Get.bottomSheet(
              const LimitExhaustedSheet(),
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
            );
            if (_generationCompleter != null &&
                !_generationCompleter!.isCompleted) {
              _generationCompleter!.complete();
            }
            return;
          }
          _generationCompleter!.completeError(errorMsg);
        }
      }
    }
  }

  Future<void> pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      selectedImage.value = File(pickedFile.path);
    }
  }

  Future<void> startGeneration(Function(int sessionId) onSuccess) async {
    final userController = Get.find<UserController>();
    if (userController.credits.value < requiredCredits) {
      Get.bottomSheet(
        const InsufficientCreditsSheet(),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
      );
      return;
    }
    if (selectedImage.value == null) {
      Get.snackbar("Error", "Please select an image first");
      return;
    }

    if (modelId == 0) {
      Get.snackbar("Error", "Model ID not found");
      return;
    }

    if (sessionId.value == null || !wsService.isConnected) {
      await _startSession();

      // Wait for connection to be established
      int retries = 0;
      while (!wsService.isConnected && retries < 20) {
        await Future.delayed(const Duration(milliseconds: 100));
        retries++;
      }

      if (!wsService.isConnected) {
        Get.snackbar("Error", "Failed to connect to server. Please try again.");
        isGenerating.value = false;
        return;
      }
    }

    isGenerating.value = true;
    _generationCompleter = Completer<void>();

    try {
      // Convert to base64
      List<int> imageBytes = await selectedImage.value!.readAsBytes();
      String base64Image = base64Encode(imageBytes);
      String extension = selectedImage.value!.path.split('.').last;
      String base64Url = "data:image/$extension;base64,$base64Image";

      print("DEBUG - Base64 Image: $base64Url");

      // Convert "Duration" (e.g., '5s') to integer
      // And "Resolution" (e.g., '540p') to its base value if needed, but table says str/int is fine.

      final Map<String, dynamic> payload = {
        "model": modelId,
        "message": "",
        "prompt": "",
        "images": [base64Url],
        "effect": selectedEffect.value,
        "duration":
            int.tryParse(selectedDuration.value.replaceAll('s', '')) ?? 5,
        "resolution": selectedResolution.value,
        "bgm": false,
        "template": selectedEffect.value,
        "sound_effect_switch": false,
        "seed": 42,
      };

      // Send via WebSocket
      bool sent = wsService.sendMessage(payload);

      if (!sent) {
        throw "Failed to send command";
      }

      // Wait for immediate error response (1.5s timeout)
      // If no error within timeout, assume it was accepted.
      try {
        await _generationCompleter!.future.timeout(
          const Duration(milliseconds: 1500),
        );
        // If it completed (which we don't explicitly do for success messages currently, but if we did):
        wsService.disconnect();
        onSuccess(sessionId.value!);
      } on TimeoutException {
        // Timeout means no error received -> Success!
        wsService.disconnect();
        onSuccess(sessionId.value!);
      } catch (err) {
        // Error received from WebSocket
        Get.snackbar(
          "Generation Failed",
          err.toString(),
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      print("Error generating video: $e");
      if (!_generationCompleter!.isCompleted) {
        // Ensure we don't show double errors
        Get.snackbar(
          "Error",
          "An error occurred: $e",
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } finally {
      isGenerating.value = false;
      _generationCompleter = null;
    }
  }
}
