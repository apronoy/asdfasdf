import 'dart:ui';
import 'package:Z99/presentation/controllers/invite_controller.dart';
import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:Z99/theams/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';

class InviteFriendView extends StatelessWidget {
  const InviteFriendView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InviteController());
    final double bottomPanelHeight = 300.h;

    return Scaffold(
      body: GlassBackground(
        child: Stack(
          children: [
            Column(
              children: [
                SizedBox(height: 40.h),
                const _Header(),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: bottomPanelHeight - 30.h),
                    child: Obx(
                      () => _Content(
                        showReferralOnly: controller.showReferralOnly.value,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Obx(
                () => _BottomGlassPanel(
                  height: bottomPanelHeight,
                  showReferralOnly: controller.showReferralOnly.value,
                  onShare: () => controller.share(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 26.sp),
            onPressed: () => Get.back(),
          ),
          const Spacer(),
          Text(
            "Invite a Friend",
            style: GoogleFonts.inter(
              color: AppColor.whiteColor,
              fontSize: 22.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final bool showReferralOnly;
  const _Content({required this.showReferralOnly});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 40.h),
          Image.asset("assets/image/invite.png", height: 180.h),
          SizedBox(height: 40.h),
          Text(
            "Invite Friends",
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            "Get Video Credits!",
            style: GoogleFonts.inter(
              color: AppColor.textHint,
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!showReferralOnly) ...[
            SizedBox(height: 12.h),
            Text(
              "When a friend downloads Vidio and enters your referral code, you both get +1 Credit.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: AppColor.whiteColor,
                fontSize: 16.sp,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomGlassPanel extends StatelessWidget {
  final double height;
  final bool showReferralOnly;
  final VoidCallback onShare;

  const _BottomGlassPanel({
    required this.height,
    required this.showReferralOnly,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          height: height,
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: showReferralOnly
                ? const _ReferralOnlySection(key: ValueKey("referral"))
                : _AwardSection(key: const ValueKey("award"), onShare: onShare),
          ),
        ),
      ),
    );
  }
}

class _AwardSection extends StatelessWidget {
  final VoidCallback onShare;
  const _AwardSection({super.key, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset("assets/icon/win.svg"),
            SizedBox(width: 8.w),
            Text(
              "Award Status",
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 22.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _AwardItem(
              icon: Icons.check_circle,
              title: "15 Credits",
              subtitle: "1 Friend",
            ),
            _AwardItem(
              icon: Icons.card_giftcard,
              title: "15 Credits",
              subtitle: "1 Friend",
            ),
            _AwardItem(
              icon: Icons.emoji_events,
              title: "15 Credits",
              subtitle: "1 Friend",
            ),
          ],
        ),
        SizedBox(height: 24.h),
        GestureDetector(onTap: onShare, child: const _ShareButton()),
      ],
    );
  }
}

class _ReferralOnlySection extends StatelessWidget {
  const _ReferralOnlySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Your referral link",
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 60.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  "https://app.com/ref/abc123xyz",
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14.sp,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Get.snackbar("Copy", "Referral link copied to clipboard");
                },
                child: Container(
                  height: 36.h,
                  width: 36.w,
                  decoration: BoxDecoration(
                    color: AppColor.textHint.withOpacity(.10),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(10.w),
                    child: SvgPicture.asset("assets/icon/copy.svg"),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShareButton extends StatelessWidget {
  const _ShareButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28.r),
        gradient: const LinearGradient(
          colors: [Color(0XFFB451C6), Color(0XFF8B61F2), Color(0XFF8AB9CE)],
        ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset("assets/icon/share.svg"),
            SizedBox(width: 8.w),
            Text(
              "Share Your Referral Code",
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AwardItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _AwardItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92.w,
      height: 92.h,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 20.sp),
          SizedBox(height: 8.h),
          Text(
            title,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            subtitle,
            style: GoogleFonts.inter(color: Colors.white70, fontSize: 11.sp),
          ),
        ],
      ),
    );
  }
}
