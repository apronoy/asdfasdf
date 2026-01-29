import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import '../../core/services/auth_service.dart';
import '../controllers/user_controller.dart';
import '../pages/common/Coin/insufficient_credits_sheet.dart';

class PromptInputController extends GetxController {
  final String modelType;
  final String provider;
  final String modelId;
  final int requiredCredits;

  PromptInputController({
    required this.modelType,
    required this.provider,
    required this.modelId,
    this.requiredCredits = 10, // Default value
  });

  final TextEditingController controller = TextEditingController();
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();

  var selectedRatio = "9:16".obs;
  var selectedFormat = "jpeg".obs;
  var selectedResolution = "4k".obs;
  var selectedStyle = "default".obs;
  var targetLanguage = "english".obs;
  var selectedFile = Rxn<XFile>();

  var selectedEffect = "zoom".obs;
  var duration = 5.0.obs;
  var bgm = false.obs;
  var template = "sexy_devil".obs;
  var soundEffectSwitch = false.obs;
  var seed = 42.obs;

  var numImages = 1.obs;
  var imageWidth = 1024.obs;
  var imageHeight = 1024.obs;
  var negativePrompt = "".obs;
  var guidanceScale = 7.5.obs;
  var steps = 50.obs;
  var sampler = "euler_a".obs;
  var enableSafetyChecker = true.obs;

  var generateAudio = false.obs;
  var voiceId = "Wise_Woman".obs;
  var speechSpeed = 1.0.obs;
  var pitch = 1.0.obs;
  var volume = 1.0.obs;
  var emotion = "Neutral".obs;

  var isGenerating = false.obs;
  var errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();

    // Set safe defaults based on provider/model
    if (modelType == "text_to_video") {
      if (provider.toLowerCase().contains("openai") ||
          modelId.toLowerCase().contains("sora")) {
        duration.value = 4.0; // Min for Sora
        imageWidth.value = 1024;
        imageHeight.value = 1024;
      } else if (provider.toLowerCase().contains("google")) {
        selectedResolution.value = "720p";
      } else {
        // Wavespeed default 5s
        duration.value = 5.0;
      }
    }
  }

  @override
  void onClose() {
    controller.dispose();
    super.onClose();
  }

  Future<void> pickFile() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      selectedFile.value = file;
    }
  }

  Future<String?> convertImageToBase64() async {
    if (selectedFile.value == null) return null;
    try {
      final bytes = await File(selectedFile.value!.path).readAsBytes();
      final base64String = base64Encode(bytes);
      // Format as Data URL so the backend recognizes it as an image
      return "data:image/jpeg;base64,$base64String";
    } catch (e) {
      print('Error converting image to base64: $e');
      return null;
    }
  }

  Future<void> generateTask(
    BuildContext context,
    Function(Map<String, dynamic> params, int sessionId) onSuccess,
  ) async {
    final userController = Get.find<UserController>();
    if (userController.credits.value < requiredCredits) {
      Get.bottomSheet(
        const InsufficientCreditsSheet(),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
      );
      return;
    }

    isGenerating.value = true;
    errorMessage.value = null;

    Map<String, dynamic> params = {};

    bool needsImage = [
      "image_editor",
      "image_tool",
      "video_upscaler",
      "image_to_3d",
      "video_effect",
    ].contains(modelType);

    if (needsImage && selectedFile.value == null) {
      isGenerating.value = false;
      errorMessage.value = "Please upload an image first";
      return;
    }

    bool isMessageRequired = [
      "text_to_image",
      "text_to_video",
    ].contains(modelType);
    if (isMessageRequired && controller.text.trim().isEmpty) {
      isGenerating.value = false;
      errorMessage.value = "Please enter your instructions/prompt";
      return;
    }

    switch (modelType) {
      case "text_to_image":
        params = {
          "message": controller.text,
          "num_images": numImages.value,
          "width": imageWidth.value,
          "height": imageHeight.value,
        };
        break;
      case "text_to_video":
        if (provider.toLowerCase().contains("google")) {
          // Google Veo
          params = {
            "message": controller.text,
            "aspect_ratio": selectedRatio.value,
            "resolution": selectedResolution.value,
          };
        } else if (provider.toLowerCase().contains("openai") ||
            modelId.toLowerCase().contains("sora")) {
          // OpenAI Sora
          params = {
            "message": controller.text,
            "duration": duration.value.toInt().toString(), // "4", "8", "12"
            "width": imageWidth.value,
            "height": imageHeight.value,
          };
          if (seed.value != -1) params["seed"] = seed.value;
        } else {
          // Wavespeed AI
          params = {
            "message": controller.text,
            "duration": duration.value.toInt(),
            "resolution": selectedResolution.value,
            "generate_audio": generateAudio.value,
            "seed": seed.value,
          };
        }
        break;
      case "image_editor":
        params = {
          "message": controller.text,
          "aspect_ratio": selectedRatio.value,
          "output_format": selectedFormat.value,
        };
        break;
      case "image_tool":
        params = {
          "message": controller.text,
          "style": selectedStyle.value,
          "target_language": targetLanguage.value,
          "target_resolution": selectedResolution.value,
        };
        break;
      case "video_upscaler":
        params = {"target_resolution": selectedResolution.value};
        break;
      case "image_to_3d":
        // Only images needed, added later
        params = {};
        break;
      case "video_effect":
        // Resolution matches int options: 480, 720, 1080
        int res = 480;
        if (selectedResolution.value.contains("720")) res = 720;
        if (selectedResolution.value.contains("1080")) res = 1080;

        params = {
          "resolution": res,
          "effect": selectedEffect.value,
          "duration": duration.value.toInt(),
          "bgm": bgm.value,
          "template": template.value,
          "sound_effect_switch": soundEffectSwitch.value,
          "seed": seed.value,
        };
        break;
      case "text_to_speech":
        params = {
          "message": controller.text,
          "voice_id": voiceId.value,
          "speed": speechSpeed.value,
          "pitch": pitch.value,
          "volume": volume.value,
          "format": selectedFormat.value.isNotEmpty
              ? selectedFormat.value
              : "mp3",
          "english_normalization": false,
          "language_boost": "auto",
        };
        if (emotion.value.isNotEmpty && emotion.value != "Neutral") {
          params["emotion"] = emotion.value;
        }
        break;
      default:
        params = {"message": controller.text};
    }

    int parsedModelId = int.tryParse(modelId) ?? 0;

    // Add base64 image if file is selected
    if (selectedFile.value != null) {
      final base64Image = await convertImageToBase64();
      if (base64Image != null) {
        params['images'] = [base64Image];
      }
    }

    final result = await _authService.createChatSession(
      modelId: parsedModelId,
      sessionType: modelType,
      imagePath: selectedFile.value?.path,
    );

    isGenerating.value = false;

    if (result.success && result.data != null) {
      onSuccess(params, result.data!['id']);
    } else {
      errorMessage.value = result.message ?? "Failed to create task";
    }
  }
}
