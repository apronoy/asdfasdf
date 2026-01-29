import 'package:get/get.dart';

class InviteController extends GetxController {
  var showReferralOnly = false.obs;

  void share() {
    showReferralOnly.value = true;
  }
}
