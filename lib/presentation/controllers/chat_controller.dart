import 'package:get/get.dart';

import '../../core/services/auth_service.dart';
import '../../data/models/image_model.dart';

class ChatController extends GetxController {
  final AuthService _authService = AuthService();

  var chatModels = <ImageModel>[].obs;
  var isLoadingModels = false.obs;
  var isFocused = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchChatModels();
  }

  Future<void> fetchChatModels({bool forceRefresh = false}) async {
    isLoadingModels.value = true;
    final result = await _authService.getModelsByType(
      'chat',
      forceRefresh: forceRefresh,
    );
    if (result.success && result.data != null) {
      chatModels.value = result.data!;
    }
    isLoadingModels.value = false;
  }

  void setFocus(bool focused) {
    isFocused.value = focused;
  }
}
