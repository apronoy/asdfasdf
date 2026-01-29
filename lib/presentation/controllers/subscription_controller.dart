import 'package:get/get.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../data/models/plan_model.dart';

class SubscriptionController extends GetxController {
  final AuthService _authService = AuthService();
  var plans = <PlanModel>[].obs;
  var isLoading = true.obs;
  var errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    fetchPlans();
  }

  Future<void> fetchPlans() async {
    isLoading.value = true;
    errorMessage.value = null;

    final response = await _authService.getPlans();

    if (response.success && response.data != null) {
      plans.value = response.data!;
      isLoading.value = false;
    } else {
      errorMessage.value = response.message ?? 'Failed to load plans';
      isLoading.value = false;
    }
  }
}
