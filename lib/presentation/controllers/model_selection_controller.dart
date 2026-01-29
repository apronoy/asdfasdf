import 'package:get/get.dart';
import '../../../core/services/auth_service.dart';
import '../../../data/models/image_model.dart';

class ModelSelectionController extends GetxController {
  final AuthService _authService = AuthService();
  var models = <ImageModel>[].obs;
  var isLoading = true.obs;
  var title = "All Models".obs;
  var modelType = RxnString();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      modelType.value = args['model_type'];
      title.value = args['title'] ?? "All Models";
    }
    fetchModels();
  }

  Future<void> fetchModels() async {
    if (modelType.value == null) {
      isLoading.value = false;
      return;
    }

    final result = await _authService.getModelsByType(modelType.value!);
    if (result.success && result.data != null) {
      models.value = result.data!;
    }
    isLoading.value = false;
  }
}
