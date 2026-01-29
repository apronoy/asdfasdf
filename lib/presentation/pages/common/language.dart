import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theams/app_color.dart';
import '../../controllers/language_controller.dart';
import '../../widgets/custom_button.dart';

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LanguageController());

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black, Color(0xFF1C0F2E), Colors.black],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 38.h),
                Text(
                  'Choose the language'.tr,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Select your preferred language below This helps us serve you better.'
                      .tr,
                  style: GoogleFonts.inter(
                    color: Colors.grey,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  'Select a language'.tr,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 16.h),
                Expanded(
                  child: Obx(() {
                    final selectedIndex = controller.selectedIndex.value;
                    return ListView.builder(
                      itemCount: controller.languages.length,
                      itemBuilder: (_, index) {
                        final isSelected = selectedIndex == index;
                        return Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                controller.languages[index],
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  fontSize: 16.sp,
                                ),
                              ),
                              trailing: isSelected
                                  ? Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.check,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    )
                                  : null,
                              onTap: () {
                                controller.selectLanguage(index);
                              },
                            ),
                            Divider(
                              color: Colors.grey,
                              height: 1,
                              thickness: 1,
                            ),
                          ],
                        );
                      },
                    );
                  }),
                ),
                Obx(
                  () => CustomButton(
                    title: 'continue'.tr,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    radius: 14.r,
                    // height: 46.h,
                    buttonColor: controller.isLanguageSelected.value
                        ? AppColor.redtext
                        : AppColor.buttonDisableColor,
                    textColor: AppColor.whiteColor,
                    onPress: controller.isLanguageSelected.value
                        ? () async {
                            await controller.saveLanguageAndContinue();
                          }
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
