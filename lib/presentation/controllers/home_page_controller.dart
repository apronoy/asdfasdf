import 'package:get/get.dart';

import '../../core/services/auth_service.dart';
import '../../data/models/image_model.dart';

class HomePageController extends GetxController {
  final AuthService _authService = AuthService();

  var imageModels = <ImageModel>[].obs;
  var videoModels = <ImageModel>[].obs;
  var textToImageModels = <ImageModel>[].obs;
  var videoEffectModels = <ImageModel>[].obs;

  var isLoadingImageModels = true.obs;
  var isLoadingVideoModels = true.obs;
  var isLoadingTextImageModels = true.obs;
  var isLoadingVideoEffectModels = true.obs;

  var isChatFocused = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAllModels();
  }

  Future<void> fetchAllModels() async {
    fetchImageModels();
    fetchVideoModels();
    fetchTextImageModels();
    fetchVideoEffectModels();
  }

  Future<void> fetchImageModels() async {
    isLoadingImageModels.value = true;
    final result = await _authService.getImageModels();
    if (result.success && result.data != null) {
      imageModels.value = result.data!;
    }
    isLoadingImageModels.value = false;
  }

  Future<void> fetchVideoModels() async {
    isLoadingVideoModels.value = true;
    final result = await _authService.getVideoModels();
    if (result.success && result.data != null) {
      videoModels.value = result.data!;
    }
    isLoadingVideoModels.value = false;
  }

  Future<void> fetchTextImageModels() async {
    isLoadingTextImageModels.value = true;
    final result = await _authService.getModelsByType('text_to_image');
    if (result.success && result.data != null) {
      textToImageModels.value = result.data!;
    }
    isLoadingTextImageModels.value = false;
  }

  Future<void> fetchVideoEffectModels() async {
    isLoadingVideoEffectModels.value = true;
    final result = await _authService.getVideoEffectModels();
    if (result.success && result.data != null) {
      videoEffectModels.value = result.data!;
    }
    isLoadingVideoEffectModels.value = false;
  }
}
