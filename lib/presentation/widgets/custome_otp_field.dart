import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// ✅ Added missing import
import 'package:google_fonts/google_fonts.dart';

import '../../theams/app_color.dart';

class CustomeOtpField extends StatelessWidget {
  final String text; // ✅ Make text customizable
  const CustomeOtpField({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // ✅ Add optional tap behavior
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.blueLiteColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          height: 56.h,
          width: 59.w,
          margin: const EdgeInsets.all(.45),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),

            color: AppColor.blueLiteColor,
          ),
          child: Center(
            child: Text(
              text, // ✅ Dynamic text
              style: GoogleFonts.inter(
                color: AppColor.whiteColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.left,
            ),
          ),
        ),
      ),
    );
  }
}
