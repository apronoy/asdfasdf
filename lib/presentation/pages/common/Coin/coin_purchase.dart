import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theams/app_color.dart';
import '../../../controllers/subscription_controller.dart';
import '../../../../data/models/plan_model.dart';

class CoinPurchasePage extends StatelessWidget {
  const CoinPurchasePage({super.key, this.isshowbtn = true});

  final bool isshowbtn;

  @override
  Widget build(BuildContext context) {
    // Inject the controller
    final controller = Get.put(SubscriptionController());

    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header with close button
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 5.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    isshowbtn
                        ? GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: EdgeInsets.all(10.r),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white70,
                                size: 28,
                              ),
                            ),
                          )
                        : const SizedBox(),
                  ],
                ),
              ),

              // Crown + Main Title
              Center(
                child: SvgPicture.asset(
                  'assets/icon/crown.svg',
                  height: 90.h,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback to crown.png if upgrade_icon.png doesn't exist
                    return SvgPicture.asset(
                      'assets/icon/crown.svg',
                      height: 90.h,
                      fit: BoxFit.contain,
                    );
                  },
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                "Popular Packages",
                style: GoogleFonts.inter(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20.h),

              // Packages Section
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (controller.errorMessage.value != null) {
                    return Center(
                      child: Text(
                        controller.errorMessage.value!,
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  if (controller.plans.isEmpty) {
                    return const Center(
                      child: Text(
                        "No packages available",
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  // Sort plans by amount/price ascending
                  final sortedPlans = List<PlanModel>.from(controller.plans)
                    ..sort((a, b) => a.amount.compareTo(b.amount));

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...sortedPlans.map((plan) {
                          // Determine discount/original price logic if any
                          // (For now, we don't have original_price in model, passing null)

                          // Use the first plan as "Starter" or check name
                          bool isStarter =
                              plan.name.toLowerCase().contains("starter") ||
                              (sortedPlans.indexOf(plan) == 0 &&
                                  plan.amount < 10);

                          return Padding(
                            padding: EdgeInsets.only(bottom: 16.h),
                            child: _buildPackageCard(
                              context: context,
                              coins: plan.wordsOrCredits,
                              price: plan.amount,
                              planName: plan.name,
                              isStarter: isStarter,
                              // If you had discount logic, apply here
                              originalPrice: null,
                              discount: null,
                            ),
                          );
                        }).toList(),
                        SizedBox(height: 40.h),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPackageCard({
    required BuildContext context,
    required int coins,
    required double price,
    String? planName,
    double? originalPrice,
    int? discount,
    bool isStarter = false,
  }) {
    final hasDiscount = originalPrice != null && discount != null;

    String getImagePath() {
      if (coins < 1000) return 'assets/image/1.png';
      if (coins < 2500) return 'assets/image/2.png';
      if (coins < 5000) return 'assets/image/3.png';
      return 'assets/image/4.png';
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomRight,
          colors: [
            AppColor.textHint.withOpacity(.51),
            AppColor.textHint2Color.withOpacity(.15),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
        child: Row(
          children: [
            // Different image for each card
            Image.asset(
              getImagePath(),
              width: 60.w,
              height: 60.h,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 16.w),

            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Coins + Price row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "$coins Coins",
                              style: GoogleFonts.inter(
                                fontSize: 22.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              planName ??
                                  (isStarter ? "Starter Pack" : "Premium Pack"),
                              style: GoogleFonts.inter(
                                fontSize: 16.sp,
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "\$${price.toStringAsFixed(2)}",
                        style: GoogleFonts.inter(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),

                  if (hasDiscount) ...[
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Text(
                          "\$${originalPrice.toStringAsFixed(2)}",
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(.13),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Text(
                            "Save $discount%",
                            style: GoogleFonts.inter(
                              color: Colors.lightGreen,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  SizedBox(height: 28.h),

                  // Buy Now button
                  Container(
                    width: double.infinity,
                    height: 42.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFFB451C6),
                          Color(0xFF8B61F2),
                          Color(0xFF8AB9CE),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(26.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.pink.withOpacity(0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(26.r),
                        onTap: () async {
                          // Example payment link logic - replace with actual gateway
                          // final url = Uri.parse("https://payment-gateway.com/pay?amount=$price");
                          // if (await canLaunchUrl(url)) await launchUrl(url);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Processing purchase for $coins coins...",
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Center(
                          child: Text(
                            "Buy Now",
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
