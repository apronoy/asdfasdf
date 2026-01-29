import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/websocket_service.dart';
import '../../data/api/endPoints.dart';
import '../../data/models/chat_message.dart';
import 'user_controller.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../pages/common/Coin/coin_purchase.dart';

class ModelChatController extends GetxController {
  final String modelName;
  final int modelId;
  final int? initialSessionId;
  final String sessionType;

  ModelChatController({
    required this.modelName,
    required this.modelId,
    this.initialSessionId,
    this.sessionType = "chat",
  });

  final List<ChatMessage> messages = <ChatMessage>[].obs;
  final TextEditingController msgController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final FocusNode focusNode = FocusNode();
  final AuthService _authService = AuthService();
  final ChatWebSocketService wsService = ChatWebSocketService();

  var isSending = false.obs;
  var isGeneratingVideo = false.obs;
  var isInitializing = true.obs;
  var sessionId = RxnInt();
  var error = RxnString();
  var isPlusMode = false.obs;
  var isSearchEnabled = false.obs;
  var selectedFile = Rxn<PlatformFile>();

  // Voice recording states
  final AudioRecorder _audioRecorder = AudioRecorder();
  var isRecording = false.obs;
  var recordingPath = RxnString();
  var recordingDuration = 0.obs;
  DateTime? _recordingStartTime;

  @override
  void onInit() {
    super.onInit();
    sessionId.value = initialSessionId;
    initializeChat();
  }

  @override
  void onClose() {
    wsService.disconnect();
    msgController.dispose();
    scrollController.dispose();
    focusNode.dispose();
    super.onClose();
  }

  Future<void> initializeChat() async {
    print("calling");
    isInitializing.value = true;
    error.value = null;

    final result = sessionId.value != null
        ? await _authService.getChatSession(sessionId.value!)
        : await _authService.createChatSession(
            modelId: modelId,
            sessionType: sessionType,
          );

    if (result.success && result.data != null) {
      sessionId.value = result.data!['id'];

      if (result.data!['messages'] != null) {
        final existingMsgs = (result.data!['messages'] as List)
            .map((msg) => ChatMessage.fromJson(msg as Map<String, dynamic>))
            .toList();
        messages.clear();
        messages.addAll(existingMsgs);
      }

      await connectWebSocket();
    } else {
      error.value = result.message ?? "Failed to initialize session";
    }
    isInitializing.value = false;
    scrollToBottom();
  }

  Future<void> connectWebSocket() async {
    final storage = StorageService();
    final token = await storage.getAccessToken();

    if (token == null) {
      error.value = "Authentication failed";
      return;
    }

    final wsUrl = "${ApiEndpoints.wsBaseUrl}${sessionId.value}/?token=$token";

    wsService.connect(
      wsUrl,
      onMessage: (data) {
        if (data['type'] == 'error' || data['status'] == 'failed') {
          isSending.value = false;
          var errorMsg = data['message'] ?? data['error'] ?? "Request failed";

          if (errorMsg.toString().contains('"message":')) {
            try {
              final decoded = json.decode(errorMsg.toString());
              errorMsg = decoded['message'] ?? errorMsg;
            } catch (e) {}
          }

          messages.add(
            ChatMessage(
              id: messages.length + 1,
              sender: 'ai',
              content: "⚠️ Error: $errorMsg",
              images: [],
              timestamp: DateTime.now(),
            ),
          );
          scrollToBottom();
          return;
        }

        // Helper to check for valid message types
        final isChatType =
            data['type'] == 'chat_message' || data['type'] == 'new_message';
        // Also consider it a message if it has content directly
        final hasContent = data['content'] != null;
        // Or if it has a message object
        final hasMessageObj = data['message'] != null && data['message'] is Map;
        // Or if it has a message string
        final hasMessageString =
            data['message'] != null && data['message'] is String;

        if (isChatType || hasContent || hasMessageObj || hasMessageString) {
          final messageData = data['message'];

          if (messageData != null && messageData is Map<String, dynamic>) {
            try {
              final incomingMsg = ChatMessage.fromJson(messageData);
              if (incomingMsg.sender != 'user') {
                isSending.value = false;
                // stop video generation overlay when AI responds
                isGeneratingVideo.value = false;
                messages.add(incomingMsg);
                scrollToBottom();
                Get.find<UserController>().fetchUserCredits();
              }
            } catch (e) {
              print("Error parsing message object: $e");
            }
          } else if (data['content'] != null) {
            isSending.value = false;
            // stop video overlay when AI responds with plain content
            isGeneratingVideo.value = false;
            messages.add(
              ChatMessage(
                id: messages.length + 1,
                sender: 'ai',
                content: data['content'].toString(),
                images: [],
                timestamp: DateTime.now(),
              ),
            );
            scrollToBottom();
            Get.find<UserController>().fetchUserCredits();
          } else if (messageData != null && messageData is String) {
            isSending.value = false;
            isGeneratingVideo.value = false;
            messages.add(
              ChatMessage(
                id: messages.length + 1,
                sender: 'ai',
                content: messageData,
                images: [],
                timestamp: DateTime.now(),
              ),
            );
            scrollToBottom();
            Get.find<UserController>().fetchUserCredits();
          }
        }
      },
      onError: (err) {
        error.value = "Connection lost. Please try again.";
      },
      onDone: () {
        isSending.value = false;
      },
    );
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );

        Future.delayed(const Duration(milliseconds: 100), () {
          if (scrollController.hasClients) {
            scrollController.jumpTo(scrollController.position.maxScrollExtent);
          }
        });
      }
    });
  }

  void togglePlusMode(bool value) {
    if (value) {
      final user = Get.find<UserController>();
      if (!user.isSubscribed.value) {
        // Redirect to CoinPurchasePage instead of snackbar
        Get.to(() => const CoinPurchasePage());
        return;
      }
    }
    isPlusMode.value = value;
  }

  void toggleSearch() {
    final user = Get.find<UserController>();
    if (!user.isSubscribed.value) {
      Get.snackbar(
        "Premium Feature",
        "Web search is for Plus users only.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }
    isSearchEnabled.value = !isSearchEnabled.value;
  }

  Future<void> startNewChat() async {
    sessionId.value = null;
    messages.clear();
    await initializeChat();
    Get.snackbar(
      "New Chat",
      "Started a new session",
      colorText: Colors.white,
      backgroundColor: Colors.black54,
    );
  }

  Future<void> pickFile() async {
    final user = Get.find<UserController>();
    if (!user.isSubscribed.value) {
      Get.snackbar(
        "Premium Feature",
        "File sharing is for Plus users only.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles();
      if (result != null) {
        selectedFile.value = result.files.single;
      }
    } catch (e) {
      print("Pick error: $e");
    }
  }

  void clearFile() {
    selectedFile.value = null;
  }

  Future<void> handleVoiceAction() async {
    final user = Get.find<UserController>();
    if (!user.isSubscribed.value) {
      Get.snackbar(
        "Premium Feature",
        "Voice chat is for Plus users only.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    if (isRecording.value) {
      // If already recording, this probably won't be called from the mic button
      // but let's handle just in case.
      return;
    }

    startRecording();
  }

  Future<void> startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        final directory = await getApplicationDocumentsDirectory();
        final path =
            '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

        const config = RecordConfig();
        await _audioRecorder.start(config, path: path);

        _recordingStartTime = DateTime.now();
        isRecording.value = true;
        recordingDuration.value = 0;

        // Timer to update duration
        _updateDuration();
      }
    } catch (e) {
      print("Start recording error: $e");
    }
  }

  void _updateDuration() {
    if (isRecording.value) {
      recordingDuration.value = DateTime.now()
          .difference(_recordingStartTime!)
          .inSeconds;
      Future.delayed(const Duration(seconds: 1), _updateDuration);
    }
  }

  Future<void> stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      isRecording.value = false;
      if (path != null) {
        recordingPath.value = path;
        // Automatically send after stopping for now, or keep it for preview?
        // User said: "when i clicked sent button it will add to screen and sent to model"
        // So we should keep the path and show the UI with a send button.
      }
    } catch (e) {
      print("Stop recording error: $e");
      isRecording.value = false;
    }
  }

  Future<void> cancelRecording() async {
    try {
      await _audioRecorder.stop();
      isRecording.value = false;
      recordingPath.value = null;
    } catch (e) {
      print("Cancel recording error: $e");
      isRecording.value = false;
    }
  }

  Future<void> sendVoiceMessage() async {
    if (recordingPath.value == null) return;

    final path = recordingPath.value!;
    recordingPath.value = null; // Clear after sending

    // Add to screen
    final userMsg = ChatMessage(
      id: messages.length + 1,
      sender: 'user',
      content: "[Voice Message]",
      images: [],
      timestamp: DateTime.now(),
      voicePath: path,
    );

    messages.add(userMsg);
    isSending.value = true;
    scrollToBottom();

    // In a real app, you'd upload the file first.
    // For now, we simulate sending the message.
    final sent = wsService.sendMessage({
      "message": "[Voice Message]",
      "content": "[Voice Message]",
      "text": "[Voice Message]",
      "voice_path": path, // Specific for voice if backend supports it
    });

    if (!sent) {
      isSending.value = false;
      Get.snackbar(
        "Connection Error",
        "Failed to send voice message.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<void> sendMessage() async {
    final text = msgController.text.trim();
    if ((text.isEmpty && selectedFile.value == null) || isSending.value) return;

    final userController = Get.find<UserController>();
    if (userController.credits.value <= 0) {
      messages.add(
        ChatMessage(
          id: messages.length + 1,
          sender: 'ai',
          content: "⚠️ You have insufficient coins, please try after recharge",
          images: [],
          timestamp: DateTime.now(),
        ),
      );
      scrollToBottom();
      return;
    }

    String content = text;
    if (selectedFile.value != null) {
      final fileInfo = "[File: ${selectedFile.value!.name}]";
      content = text.isEmpty ? fileInfo : "$fileInfo\n$text";
    }

    final userMsg = ChatMessage(
      id: messages.length + 1,
      sender: 'user',
      content: content,
      images: [],
      timestamp: DateTime.now(),
    );

    messages.add(userMsg);
    msgController.clear();
    selectedFile.value = null;
    isSending.value = true;

    final lower = content.toLowerCase();
    if (sessionType.toLowerCase().contains('video') ||
        lower.contains('video') ||
        lower.contains('make a video') ||
        lower.contains('create a video') ||
        lower.contains('generate video') ||
        lower.contains('render video')) {
      isGeneratingVideo.value = true;
    } else {
      isGeneratingVideo.value = false;
    }
    scrollToBottom();

    final sent = wsService.sendMessage({
      "message": content,
      "content": content,
      "text": content,
      "search_enabled": isSearchEnabled.value,
    });
    if (!sent) {
      isSending.value = false;
      Get.snackbar(
        "Connection Error",
        "Failed to send message. Please checking your internet connection.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }
}
