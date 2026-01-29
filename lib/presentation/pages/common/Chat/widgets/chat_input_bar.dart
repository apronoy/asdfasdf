import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../../theams/app_color.dart';

class ChatInputBar extends StatelessWidget {
  final VoidCallback? onTapInput;
  const ChatInputBar({super.key, this.onTapInput});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapInput,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: AppColor.textHint2Color.withOpacity(0.18),
          borderRadius: BorderRadius.circular(32.r),
          border: Border.all(color: Colors.indigo),
        ),
        child: Row(
          children: [
            Expanded(
              child: IgnorePointer(
                child: TextField(
                  readOnly: true,
                  style: GoogleFonts.inter(color: AppColor.whiteColor),
                  decoration: InputDecoration(
                    hintText: "Ask me!",
                    hintStyle: GoogleFonts.inter(
                      color: AppColor.whiteLiteColor,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.camera_alt, color: Colors.white70),
              onPressed: onTapInput,
            ),
          ],
        ),
      ),
    );
  }
}