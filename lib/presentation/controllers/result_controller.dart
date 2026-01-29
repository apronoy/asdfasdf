import 'package:video_player/video_player.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../core/services/websocket_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/auth_service.dart';
import '../../data/api/endPoints.dart';
import 'user_controller.dart';
import '../pages/common/Coin/insufficient_credits_sheet.dart';
import 'package:Z99/core/utils/url_util.dart';
import '../pages/common/Coin/limit_exhausted_sheet.dart';

class ResultController extends GetxController {
  final int sessionId;
  final String modelType;
  final Map<String, dynamic> initialParams;

  ResultController({
    required this.sessionId,
    required this.modelType,
    required this.initialParams,
  });

  final ChatWebSocketService wsService = ChatWebSocketService();
  final AuthService _authService = AuthService();

  var resultUrl = RxnString();
  var textContent = RxnString();
  var isProcessing = true.obs;
  var error = RxnString();

  VideoPlayerController? videoController;
  var isVideoInitialized = false.obs;
  bool isInitializingVideo = false;

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  @override
  void onClose() {
    wsService.disconnect();
    videoController?.dispose();
    super.onClose();
  }

  Future<void> loadInitialData() async {
    final result = await _authService.getChatSession(sessionId);
    if (result.success && result.data != null) {
      final sessionData = result.data!;
      final List<dynamic> messages = sessionData['messages'] ?? [];
      if (messages.isNotEmpty) {
        final lastMsg = messages.last;

        if (lastMsg['images'] != null &&
            (lastMsg['images'] as List).isNotEmpty) {
          resultUrl.value = UrlUtil.sanitizeUrl(lastMsg['images'][0]);
        } else if (lastMsg['attachments'] != null &&
            (lastMsg['attachments'] as List).isNotEmpty) {
          resultUrl.value = UrlUtil.sanitizeUrl(
            lastMsg['attachments'][0]['file'],
          );
        }

        if (resultUrl.value == null && lastMsg['content'] != null) {
          textContent.value = lastMsg['content'].toString();
        }

        if (resultUrl.value != null || textContent.value != null) {
          isProcessing.value = false;
          if (resultUrl.value != null) {
            _checkAndInitMedia(resultUrl.value!);
          }
        }
      }
    } else if (!result.success) {
      error.value = result.message ?? "Failed to load session details";
      isProcessing.value = false;
    }

    _connectWebSocket();
  }

  void _checkAndInitMedia(String url) {
    final lowerUrl = url.toLowerCase();
    final isActuallyVideo =
        lowerUrl.endsWith('.mp4') ||
        lowerUrl.endsWith('.mov') ||
        lowerUrl.contains('.mp4?') ||
        lowerUrl.contains('.mov?');

    final isActuallyImage =
        lowerUrl.endsWith('.jpg') ||
        lowerUrl.endsWith('.jpeg') ||
        lowerUrl.endsWith('.png') ||
        lowerUrl.endsWith('.webp') ||
        lowerUrl.contains('.jpg?') ||
        lowerUrl.contains('.jpeg?') ||
        lowerUrl.contains('.png?') ||
        lowerUrl.contains('.webp?');

    // Only treat as video if extension matches OR it's a video model AND not an obvious image
    final isVideo =
        isActuallyVideo ||
        (modelType.toLowerCase().contains("video") && !isActuallyImage);

    if (isVideo) {
      initializeVideo(url);
    }
  }

  Future<void> _connectWebSocket() async {
    final storage = StorageService();
    final token = await storage.getAccessToken();

    if (token == null) {
      error.value = "Authentication failed";
      isProcessing.value = false;
      return;
    }

    final wsUrl = "${ApiEndpoints.wsBaseUrl}$sessionId/?token=$token";

    wsService.connect(
      wsUrl,
      onError: (err) {
        error.value = "Connection failed: $err";
        isProcessing.value = false;
      },
      onMessage: (data) {
        // 1. Always print the raw response to console as requested
        print("AI WS RESPONSE: $data");

        final String? type = data['type']?.toString().toLowerCase();

        // Handle credit updates from 'remaining_credits' or fallback keys
        final rawCredits =
            data['remaining_credits'] ??
            data['credits_balance'] ??
            data['credits'];
        if (rawCredits != null) {
          final newCredits =
              double.tryParse(rawCredits.toString())?.toInt() ?? 0;
          Get.find<UserController>().updateCredits(newCredits);
        }

        // 2. Handle specific response types
        if (type == 'limit exceed' || type == 'limit exceeded') {
          print("AI STATUS: LIMIT EXCEEDED");
          isProcessing.value = false;
          error.value = data['message'] ?? "Limit exceeded";
          Get.bottomSheet(
            const LimitExhaustedSheet(),
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
          );
          return;
        }

        if (type == 'error') {
          print("AI STATUS: ERROR");
          isProcessing.value = false;
          var errorMsg =
              data['message'] ?? data['error'] ?? "An error occurred";
          error.value = errorMsg.toString();

          final String lowerErr = errorMsg.toString().toLowerCase();
          if (lowerErr.contains("insufficient") ||
              lowerErr.contains("enough") ||
              lowerErr.contains("fund") ||
              lowerErr.contains("coin")) {
            Get.bottomSheet(
              const InsufficientCreditsSheet(),
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
            );
          }
          return;
        }

        if (type == 'new_message') {
          print("AI STATUS: NEW MESSAGE RECEIVED");
          final message = data['message'];
          if (message != null && message is Map) {
            final sender = message['sender']?.toString().toLowerCase();

            // Only extract result from AI sender
            if (sender == 'ai') {
              String? newUrl;

              // Extract from images array as per documentation
              if (message['images'] != null &&
                  (message['images'] as List).isNotEmpty) {
                newUrl = UrlUtil.sanitizeUrl(message['images'][0]);
              }
              // Fallback to attachments if needed
              else if (message['attachments'] != null &&
                  (message['attachments'] as List).isNotEmpty) {
                newUrl = UrlUtil.sanitizeUrl(message['attachments'][0]['file']);
              }

              if (newUrl != null && newUrl != resultUrl.value) {
                print("MEDIA DETECTED: $newUrl");
                resultUrl.value = newUrl;
                isProcessing.value = false;
                _checkAndInitMedia(newUrl);
              }

              // Internal log for text content
              if (message['content'] != null &&
                  message['content'].toString().isNotEmpty) {
                String content = message['content'].toString();
                print("AI TEXT CONTENT: $content");

                // Detect error messages sent as plain text content
                String lowerContent = content.toLowerCase();
                if (lowerContent.contains("invalid") ||
                    lowerContent.contains("failed") ||
                    lowerContent.contains("error")) {
                  error.value = content;
                  isProcessing.value = false;
                }
                // If it's not an image/video result but just text (like chat or code), show it
                else if (resultUrl.value == null) {
                  textContent.value = content;
                  isProcessing.value = false;
                }
              }
            } else {
              print("Ignoring $sender message echo.");
            }
          }
        }

        // Final safety check: if we see 'completed' or 'success' in top level status
        final status = data['status']?.toString().toLowerCase();
        if (status == 'completed' || status == 'success') {
          isProcessing.value = false;
        }
      },
    );

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (wsService.isConnected &&
          resultUrl.value == null &&
          initialParams.isNotEmpty) {
        wsService.sendMessage(initialParams);
      } else if (!wsService.isConnected && resultUrl.value == null) {
        _retrySendingParams(1);
      }
    });
  }

  void _retrySendingParams(int attempt) {
    if (attempt > 3) {
      error.value =
          "Failed to connect to generation service after multiple attempts.";
      isProcessing.value = false;
      return;
    }

    Future.delayed(const Duration(seconds: 1), () {
      if (wsService.isConnected && resultUrl.value == null) {
        wsService.sendMessage(initialParams);
      } else if (resultUrl.value == null) {
        _retrySendingParams(attempt + 1);
      }
    });
  }

  Future<void> initializeVideo(String url) async {
    if (isInitializingVideo) return;
    isInitializingVideo = true;

    try {
      if (videoController != null) {
        await videoController!.dispose();
      }
      videoController = VideoPlayerController.networkUrl(Uri.parse(url));
      await videoController!.initialize();
      isVideoInitialized.value = true;
      videoController!.play();
      videoController!.setLooping(true);
    } catch (e) {
      debugPrint("Video initialization failed: $e");
    } finally {
      isInitializingVideo = false;
    }
  }

  void toggleVideoPlay() {
    if (videoController != null) {
      videoController!.value.isPlaying
          ? videoController!.pause()
          : videoController!.play();
      isVideoInitialized.refresh(); // To trigger UI update if needed
    }
  }
}
