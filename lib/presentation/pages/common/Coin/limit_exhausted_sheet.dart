import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:Z99/presentation/pages/common/Coin/coin_purchase.dart';

class LimitExhaustedSheet extends StatelessWidget {
  const LimitExhaustedSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF161F42), // Dark blue-ish theme matching UI
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 48.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 16.h),

          // Close button (optional, but good for UX)
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: EdgeInsets.all(6.r),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: Colors.white70, size: 20.sp),
              ),
            ),
          ),

          // Image / Gift Box
          SizedBox(height: 10.h),
          Image.asset(
            'assets/image/crown.png', // Fallback to crown if gift not available, or use specific asset
            width: 120.w,
            height: 120.w,
            fit: BoxFit.contain,
          ),
          SizedBox(height: 24.h),

          // Title
          Text(
            "Free User Requests left: 0",
            style: GoogleFonts.inter(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.h),

          // Subtitle
          Text(
            "You can watch ads to get more free coins.",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.white70),
          ),
          SizedBox(height: 32.h),

          // Ads Options
          Row(
            children: [
              Expanded(
                child: _buildAdOption(
                  context,
                  coins: 2,
                  label: "Watch an ad",
                  isDouble: false,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _buildAdOption(
                  context,
                  coins: 5,
                  label: "Watch 2 ads",
                  isDouble: true,
                ),
              ),
            ],
          ),
          SizedBox(height: 32.h),

          // Buy Coin Button
          Container(
            width: double.infinity,
            height: 52.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFB451C6),
                  Color(0xFF8B61F2),
                  Color(0xFF8AB9CE),
                ],
              ),
              borderRadius: BorderRadius.circular(26.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF8B61F2).withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(26.r),
                onTap: () {
                  Navigator.pop(context); // Close sheet
                  Get.to(() => const CoinPurchasePage());
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      color: Colors.white,
                      size: 22.sp,
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      "Buy coin",
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _buildAdOption(
    BuildContext context, {
    required int coins,
    required String label,
    required bool isDouble,
  }) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF23254C),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4.r),
            ),
            child: Text(
              "AD",
              style: GoogleFonts.inter(
                fontSize: 10.sp,
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
            ),
          ),
          SizedBox(height: 12.h),

          // Stacked avatars placeholder (optional, mimicking the design)
          SizedBox(
            height: 30.h,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 10,
                  child: CircleAvatar(
                    radius: 12.r,
                    backgroundColor: Colors.grey,
                    child: Icon(Icons.person, size: 14.sp, color: Colors.white),
                  ),
                ),
                CircleAvatar(
                  radius: 12.r,
                  backgroundColor: Colors.blueGrey,
                  child: Icon(Icons.person, size: 14.sp, color: Colors.white),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),

          Text(
            "$coins Requests",
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),

          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 10.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDouble
                    ? [const Color(0xFFB451C6), const Color(0xFF8B61F2)]
                    : [
                        const Color(0xFF8B61F2).withOpacity(0.5),
                        const Color(0xFF8AB9CE).withOpacity(0.5),
                      ],
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
