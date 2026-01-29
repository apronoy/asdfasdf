import 'package:Z99/presentation/controllers/user_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../pages/add/choose_creation_view.dart';
import '../pages/common/Chat/widgets/modelChatView.dart';
import '../pages/common/chat_model/tools_page.dart';
import '../pages/history/history.dart'; // HistoryController
import '../../../theams/app_color.dart';
import 'chat_controller.dart';

class BottomNavController extends GetxController
    with GetSingleTickerProviderStateMixin {
  var currentIndex = 0.obs;
  late AnimationController animationController;

  // Flag to show the sheet only once (first time user opens Chat tab)
  final hasShownChatSheet = false.obs;

  @override
  void onInit() {
    super.onInit();
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    animationController.value = currentIndex.value / 5;
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }

  void onTabChanged(int index) {
    if (index == 2) return; // skip the floating + button

    currentIndex.value = index;
    animationController.animateTo(index / 5);

    // Refresh history when switching to "My Works" tab
    if (index == 3) {
      if (Get.isRegistered<HistoryController>()) {
        Get.find<HistoryController>().fetchSessions();
      }
    }

    // Show model selection sheet when switching to Chat tab (index 1)
    if (index == 1) {
      _showModelSelectionSheetWithDelay();
     // hasShownChatSheet.value = true;
    }
  }

  void _showModelSelectionSheetWithDelay() {
    Future.delayed(const Duration(milliseconds: 80), () {
      // Prevent showing if another sheet/dialog is already open
      if (Get.isBottomSheetOpen == true || Get.isDialogOpen == true) {
        return;
      }

      try {
        final chatController = Get.find<ChatController>();
        _showModelSelectionSheet(chatController);
      } catch (e) {
        debugPrint("Failed to show model selection sheet: $e");
      }
    });
  }

  void _showModelSelectionSheet(ChatController controller) {
    controller.fetchChatModels(forceRefresh: true);

    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1B4B), Color(0xFF0F0F1A)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.52,
          maxChildSize: 0.96,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                // Drag handle
                Padding(
                  padding: const EdgeInsets.only(top: 14, bottom: 12),
                  child: Container(
                    width: 48,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),

                // Header + AI Tools button
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      Text(
                        "My Bots",
                        style: GoogleFonts.inter(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () {
                          Get.back(); // close sheet
                          Get.to(() => const GptsToolsScreen());
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.textHint.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                "assets/icon/tool.svg",
                                height: 18.h,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                "AI Tools",
                                style: GoogleFonts.inter(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 16.h),

                // Model grid
                Expanded(
                  child: Obx(() => GridView.builder(
                    controller: scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 8.h,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 20.h,
                      crossAxisSpacing: 16.w,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: controller.chatModels.length + 1,
                    itemBuilder: (context, index) {
                      // "Add Tools" card
                      if (index == controller.chatModels.length) {
                        return _buildCircularModelCard(
                          isPng: false,
                          pngPath: '',
                          modelName: 'Add Tools',
                          svgPath: 'assets/icon/plus.svg',
                          color: Colors.purple[600]!,
                          isSelected: false,
                          isLocked: false,
                          onTap: () {
                            Get.back();
                            Get.to(() => const ChooseCreationView());
                          },
                        );
                      }

                      final model = controller.chatModels[index];
                      final modelNameLower = model.name.toLowerCase();

                      String svgPath = '';
                      String pngPath = '';
                      bool isPng = false;
                      Color modelColor = Colors.indigo;

                      if (modelNameLower.contains('gemini') &&
                          modelNameLower.contains('flash')) {
                        pngPath = 'assets/image/gemini.png';
                        isPng = true;
                        modelColor = const Color(0xFF4285F4);
                      } else if (modelNameLower.contains('gemini')) {
                        svgPath = 'assets/icon/gemini.svg';
                        isPng = false;
                        modelColor = const Color(0xFF1A73E8);
                      } else if (modelNameLower.contains('deepseek')) {
                        svgPath = 'assets/icon/ds.svg';
                        isPng = false;
                        modelColor = const Color(0xFF673AB7);
                      } else {
                        pngPath = 'assets/image/gemini.png';
                        isPng = true;
                        modelColor = Colors.indigo;
                      }

                      final userSubscribed =
                          Get.find<UserController>().isSubscribed.value;
                      final bool isLocked = !userSubscribed &&
                          !model.name.toLowerCase().contains("z99") &&
                          !(model.modelType == 'chat' &&
                              model.modelId.toLowerCase().contains("deepseek"));

                      return _buildCircularModelCard(
                        modelName: model.name,
                        pngPath: pngPath,
                        svgPath: svgPath,
                        color: modelColor,
                        isSelected: false,
                        isPng: isPng,
                        isLocked: isLocked,
                        onTap: () {
                          Get.back();
                          Future.delayed(
                            const Duration(milliseconds: 150),
                                () {
                              Get.to(
                                    () => ModelChatView(
                                  modelName: model.name,
                                  modelId: model.id,
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  )),
                ),
              ],
            );
          },
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    );
  }

  // ────────────────────────────────────────────────
  //  You need to define this method somewhere
  //  (either here, in a widgets file, or import from chatview.dart)
  // ────────────────────────────────────────────────
  Widget _buildCircularModelCard({
    required String modelName,
    required String svgPath,
    required String pngPath,
    required Color color,
    required bool isSelected,
    required bool isPng,
    required bool isLocked,
    required VoidCallback onTap,
  }) {
    // Copy-paste your original implementation from chatview.dart here
    // Example skeleton (replace with your full code):

    return GestureDetector(
      onTap: isLocked
          ? () => Get.snackbar(
        "Upgrade to Pro",
        "Subscribe to unlock $modelName and more premium features!",
        backgroundColor: AppColor.topCreditColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      )
          : onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 88.r,
                height: 88.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isSelected
                      ? RadialGradient(
                    colors: [
                      color.withOpacity(0.45),
                      color.withOpacity(0.15),
                    ],
                    center: Alignment.topLeft,
                  )
                      : null,
                  color: isSelected ? null : Colors.white.withOpacity(0.06),
                  border: Border.all(
                    color: isSelected ? color : Colors.transparent,
                    width: 2.5,
                  ),
                  boxShadow: isSelected
                      ? [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ]
                      : null,
                ),
                child: Center(
                  child: isPng
                      ? Image.asset(pngPath, height: 48.r, width: 48.r)
                      : SvgPicture.asset(svgPath, height: 48.r, width: 48.r),
                ),
              ),
              if (isLocked)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.lock, color: Colors.amber, size: 16.r),
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            modelName,
            style: GoogleFonts.inter(
              color: isLocked
                  ? Colors.white38
                  : (isSelected ? Colors.white : Colors.white70),
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void selectChatTab() {
    onTabChanged(1);
  }
}