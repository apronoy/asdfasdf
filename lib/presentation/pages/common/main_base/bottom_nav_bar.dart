import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../../../theams/app_color.dart';
import '../../add/choose_creation_view.dart';
import '../../home/home_view.dart';
import '../../history/history.dart';
import '../Chat/chatview.dart';
import '../../Profile/profile_view.dart';
import '../../../widgets/glass_background.dart';
import '../../../controllers/bottom_nav_controller.dart';

class CurvedNavWrapper extends StatelessWidget {
  const CurvedNavWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return const _HomeScreen();
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen();

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BottomNavController());

    final List<Widget> pages = [
      HomeView(onChatInputTapped: () => controller.selectChatTab()),
      const ChatView(),
      const ChooseCreationView(),
      const HistoryView(),
      const ProfileView(),
    ];

    final List<Widget> icons = [
      SvgPicture.asset("assets/icon/home.svg"),
      SvgPicture.asset("assets/icon/chat.svg"),
      SvgPicture.asset("assets/icon/add.svg"),
      SvgPicture.asset("assets/icon/history.svg"),
      SvgPicture.asset("assets/icon/user.svg"),
    ];

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GlassBackground(
          child: Stack(
            children: [
              Obx(
                () => IndexedStack(
                  index: controller.currentIndex.value == 2
                      ? 0
                      : controller.currentIndex.value,
                  children: pages,
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: CurvedNavigationBar(
                  icons: icons,
                  labels: const ['Home', 'Chat', '', 'My Works', 'Profile'],
                  controller: controller,
                ),
              ),
              Positioned(
                bottom: 82.h - 52.h,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () => Get.to(() => const ChooseCreationView()),
                    child: Transform.rotate(
                      angle: pi / 4,
                      child: Container(
                        width: 50.w,
                        height: 50.h,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFB451C6),
                              Color(0xFF8B61F2),
                              Color(0xFF8AB9CE),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10.r),
                          boxShadow: [
                            BoxShadow(color: Colors.black38, blurRadius: 12.r),
                          ],
                        ),
                        child: Transform.rotate(
                          angle: -pi / 4,
                          child: Icon(
                            Icons.add,
                            color: AppColor.whiteColor,
                            size: 24.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CurvedNavigationBar extends StatelessWidget {
  final List<Widget> icons;
  final List<String> labels;
  final BottomNavController controller;

  const CurvedNavigationBar({
    super.key,
    required this.icons,
    required this.labels,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.94,
      height: 82.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26.r),
        boxShadow: [
          BoxShadow(
            color: AppColor.blackColor.withOpacity(.21),
            blurRadius: 18.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: controller.animationController,
            builder: (_, __) => CustomPaint(
              size: Size(double.infinity, 74.h),
              painter: _NavPainter(controller.animationController.value),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(icons.length, (i) {
              if (i == 2) return SizedBox(width: 64.w);
    
              return GestureDetector(
                onTap: () => controller.onTabChanged(i),
                child: Obx(() {
                  final isSelected = i == controller.currentIndex.value;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        transform: Matrix4.translationValues(
                          0,
                          isSelected ? -10.h : 10.h,
                          0,
                        ),
                        width: 60.w,
                        height: 42.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? const Color(0xFF161F42)
                              : Colors.transparent,
                        ),
                        child: Center(
                          child: SizedBox(
                            width: 20.w,
                            height: 20.h,
                            child: ColorFiltered(
                              colorFilter: ColorFilter.mode(
                                isSelected ? AppColor.textHint : Colors.grey,
                                BlendMode.srcIn,
                              ),
                              child: icons[i],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        labels[i],
                        style: GoogleFonts.inter(
                          fontSize: 10.sp,
                          color: isSelected ? AppColor.textHint : Colors.grey,
                        ),
                      ),
                      SizedBox(height: 8.h),
                    ],
                  );
                }),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _NavPainter extends CustomPainter {
  final double position;
  _NavPainter(this.position);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF161F42);
    const double s = 0.2;
    final double l = position + (1 / 5 - s) / 2;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(106.r),
    );
    canvas.clipRRect(rrect);

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo((l - 0.1) * size.width, 0)
      ..cubicTo(
        (l + s * 0.2) * size.width,
        size.height * 0.05,
        l * size.width,
        size.height * 0.55,
        (l + s * 0.5) * size.width,
        size.height * 0.55,
      )
      ..cubicTo(
        (l + s) * size.width,
        size.height * 0.55,
        (l + s - s * 0.2) * size.width,
        size.height * 0.05,
        (l + s + 0.1) * size.width,
        0,
      )
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_NavPainter oldDelegate) =>
      oldDelegate.position != position;
}
