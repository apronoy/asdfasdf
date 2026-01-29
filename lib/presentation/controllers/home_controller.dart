import 'package:get/get.dart';

import '../../views/effects_result_view.dart';

class HomeController extends GetxController {
  var selectedImageUrl = ''.obs;
  var isGenerating = false.obs;

  void selectImage(String url) {
    selectedImageUrl.value = url;
  }

  void generateEffect() {
    isGenerating.value = true;
    Future.delayed(const Duration(seconds: 2), () {
      // Simulate generation - replace with real API
      selectedImageUrl.value =
          "https://example.com/generated-young-man.jpg"; // mock result
      isGenerating.value = false;
      Get.to(() => const EffectsResultView());
    });
  }
}
