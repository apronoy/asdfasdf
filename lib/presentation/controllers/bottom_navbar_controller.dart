// bottomnavigationbar_controller.dart
import 'package:get/get.dart';

class BottomnavigationbarCon extends GetxController {
  var selectedIndex = 1.obs; // 1 = Chat selected by default

  void selectIndex(int index) {
    if (index != 2) {
      // Center is not selectable for pages
      selectedIndex.value = index;
    }
  }

  void onCenterTap() {
    // Your action for +
    Get.snackbar("Action", "Center button tapped!");
  }
}
