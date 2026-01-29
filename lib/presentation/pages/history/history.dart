import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:Z99/theams/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:Z99/core/services/auth_service.dart';
import 'package:Z99/presentation/pages/common/Chat/chatview.dart';
import 'package:Z99/presentation/pages/add/result_page.dart';

import '../common/Chat/widgets/modelChatView.dart';

class HistoryController extends GetxController {
  final AuthService _authService = AuthService();

  var selectedIndex = 0.obs;
  var sessions = <Map<String, dynamic>>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSessions();
  }

  Future<void> fetchSessions() async {
    isLoading.value = true;
    final result = await _authService.getChatSessions();
    if (result.success && result.data != null) {
      sessions.value = result.data!;
    }
    isLoading.value = false;
  }

  void changeIndex(int index) {
    selectedIndex.value = index;
  }
}

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HistoryController());

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,

        title: Text(
          'History',
          style: GoogleFonts.inter(
            color: AppColor.whiteColor,
            fontWeight: FontWeight.bold,
            fontSize: 22.sp,
          ),
        ),
        centerTitle: true,
      ),
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 20.h),
              Obx(
                () => _CustomTopTabBar(
                  selectedIndex: controller.selectedIndex.value,
                  onChanged: (index) => controller.changeIndex(index),
                ),
              ),
              SizedBox(height: 40.h),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }
                  if (controller.sessions.isEmpty) {
                    return _buildEmptyState(controller.selectedIndex.value);
                  }
                  return _buildSessionList(controller);
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionList(HistoryController controller) {
    final filteredSessions = controller.sessions.where((s) {
      if (controller.selectedIndex.value == 0) {
        return s['session_type'] == 'chat';
      } else {
        return s['session_type'] != 'chat';
      }
    }).toList();

    if (filteredSessions.isEmpty) {
      return _buildEmptyState(controller.selectedIndex.value);
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      itemCount: filteredSessions.length,
      itemBuilder: (context, index) {
        final session = filteredSessions[index];
        final dynamic modelObj = session['model'];

        // Strictly prioritize the AI Model Name (e.g. "GPT-4")
        String? modelName;

        if (modelObj is Map) {
          modelName =
              modelObj['name']?.toString() ?? modelObj['model_id']?.toString();
        }

        // If not found in the nested object, check top-level model_name
        modelName ??= session['model_name']?.toString();

        // Last resort: AI Assistant
        final String title = modelName ?? 'AI Assistant';

        // Extract Model ID for navigation
        int modelId = 0;
        if (modelObj is Map) {
          modelId = int.tryParse(modelObj['id']?.toString() ?? '0') ?? 0;
        } else {
          modelId = int.tryParse(modelObj?.toString() ?? '0') ?? 0;
        }

        return GestureDetector(
          onTap: () {
            if (session['session_type'] == 'chat') {
              Get.to(
                () => ModelChatView(
                  modelName: title,
                  modelId: modelId,
                  sessionId: session['id'],
                ),
              );
            } else {
              Get.to(
                () => ResultPage(
                  prompt: title,
                  model: title,
                  ratio: "9:16",
                  modelType: session['session_type'] ?? 'text_to_image',
                  sessionId: session['id'],
                  initialParams: const {},
                ),
              );
            }
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 20.h),
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.white38, size: 20.sp),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(int selectedIndex) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            selectedIndex == 0 ? Icons.chat_bubble_outline : Icons.auto_awesome,
            color: Colors.white24,
            size: 64.sp,
          ),
          SizedBox(height: 16.h),
          Text(
            selectedIndex == 0 ? "No chat history" : "No creations yet",
            style: GoogleFonts.inter(color: Colors.white38, fontSize: 16.sp),
          ),
        ],
      ),
    );
  }
}

class _CustomTopTabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const _CustomTopTabBar({
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 57.h,
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: selectedIndex == 0
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: SizedBox(
              width: MediaQuery.of(context).size.width / 2 - 2.w,
              height: double.infinity,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColor.textHint.withOpacity(.10),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(12.r),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -6.h,
                    child: Container(
                      width: 85.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        color: AppColor.textHint.withOpacity(.71),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              _TabItem(
                title: 'Chat History',
                isSelected: selectedIndex == 0,
                onTap: () => onChanged(0),
              ),
              _TabItem(
                title: 'Creation',
                isSelected: selectedIndex == 1,
                onTap: () => onChanged(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.translucent,
        child: Center(
          child: Text(
            title,
            style: GoogleFonts.inter(
              color: AppColor.textHint,
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
