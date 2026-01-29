import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:Z99/theams/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../controllers/edit_profile_controller.dart';

class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EditProfileController());

    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_outlined,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Edit Profile',
                        style: GoogleFonts.inter(
                          color: AppColor.whiteColor,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(width: 48.w),
                    ],
                  ),
                  SizedBox(height: 32.h),
                  Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => controller.pickImage(),
                          child: Container(
                            width: 125.w,
                            height: 125.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(42.r),
                              color: AppColor.textHint.withOpacity(0.10),
                              border: Border.all(
                                color: Colors.white10,
                                width: 2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(42.r),
                              child: Obx(() {
                                if (controller.imageFile.value != null) {
                                  return Image.file(
                                    controller.imageFile.value!,
                                    fit: BoxFit.cover,
                                  );
                                }
                                final url =
                                    controller.userController.avatarUrl.value;
                                if (url.isNotEmpty && url != "null") {
                                  return CachedNetworkImage(
                                    imageUrl: url,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        _buildDefaultAvatar(),
                                  );
                                }
                                return _buildDefaultAvatar();
                              }),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -2.h,
                          right: -2.w,
                          child: GestureDetector(
                            onTap: () => controller.pickImage(),
                            child: Container(
                              width: 32.w,
                              height: 32.w,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0XFFB451C6),
                                    Color(0XFF8B61F2),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black45,
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.camera_alt,
                                size: 16.sp,
                                color: AppColor.whiteColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 32.h),
                  _label('First Name'),
                  _inputField(
                    controller: controller.firstNameController,
                    hint: 'First Name',
                  ),
                  SizedBox(height: 20.h),
                  _label('Last Name'),
                  _inputField(
                    controller: controller.lastNameController,
                    hint: 'Last Name',
                  ),
                  SizedBox(height: 20.h),
                  _label('Email'),
                  _inputField(
                    controller: controller.emailController,
                    hint: 'Email',
                    enabled: false,
                  ),
                  SizedBox(height: 60.h),
                  Obx(() {
                    final isSaving = controller.isSaving.value;
                    final isFetching =
                        controller.userController.isLoading.value;
                    return GestureDetector(
                      onTap: (isSaving || isFetching)
                          ? null
                          : () => controller.saveProfile(),
                      child: Container(
                        width: double.infinity,
                        height: 52.h,
                        margin: EdgeInsets.only(bottom: 20.h),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30.r),
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0XFFB451C6),
                              Color(0XFF8B61F2),
                              Color(0XFF8AB9CE),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0XFF8B61F2).withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Center(
                          child: (isSaving || isFetching)
                              ? SizedBox(
                                  width: 24.w,
                                  height: 24.w,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Save Changes',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Center(
      child: SvgPicture.asset(
        "assets/icon/person.svg",
        width: 60.w,
        height: 60.h,
        colorFilter: ColorFilter.mode(
          AppColor.textHint.withOpacity(0.75),
          BlendMode.srcIn,
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w),
      child: Text(
        text,
        style: GoogleFonts.inter(
          color: Colors.white70,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    bool enabled = true,
  }) {
    return Container(
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      height: 52.h,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: enabled ? Colors.white.withOpacity(0.12) : Colors.white10,
        ),
      ),
      child: Center(
        child: TextField(
          controller: controller,
          enabled: enabled,
          style: GoogleFonts.inter(
            color: enabled ? Colors.white : Colors.white38,
            fontSize: 16.sp,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(
              color: Colors.white24,
              fontSize: 16.sp,
            ),
            border: InputBorder.none,
            isDense: true,
          ),
        ),
      ),
    );
  }
}
