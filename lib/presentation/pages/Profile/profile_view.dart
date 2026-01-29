import 'dart:io';
import 'package:Z99/presentation/pages/Profile/about_us.dart';
import 'package:Z99/presentation/pages/Profile/edit_profile.dart';
import 'package:Z99/presentation/pages/Profile/help&support.dart';
import 'invoice_view.dart';
import 'package:Z99/presentation/pages/common/Coin/subscription_page.dart';
import 'package:Z99/presentation/pages/Profile/notification_settings.dart';
import 'package:Z99/presentation/pages/Profile/security.dart';
import 'package:Z99/presentation/pages/Profile/transaction.dart';
import 'package:Z99/presentation/pages/common/language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theams/app_color.dart';
import '../../../core/services/auth_service.dart';
import '../../controllers/user_controller.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              children: [
                SizedBox(height: 40.h),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Obx(() {
                      final userController = Get.find<UserController>();
                      final localPath = userController.localAvatarPath.value;
                      final networkUrl = userController.avatarUrl.value;

                      return Container(
                        width: 100.r,
                        height: 100.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColor.textHint.withOpacity(0.1),
                          border: Border.all(color: Colors.white24, width: 2),
                        ),
                        child: ClipOval(
                          child:
                              (localPath.isNotEmpty &&
                                  File(localPath).existsSync())
                              ? Image.file(
                                  File(localPath),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildNetworkAvatar(networkUrl),
                                )
                              : _buildNetworkAvatar(networkUrl),
                        ),
                      );
                    }),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Obx(() {
                  final userController = Get.find<UserController>();
                  String displayName =
                      "${userController.firstName.value} ${userController.lastName.value}"
                          .trim();
                  if (displayName.isEmpty)
                    displayName = userController.userName.value;
                  if (displayName.isEmpty) displayName = "User";

                  return Text(
                    displayName,
                    style: GoogleFonts.inter(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }),
                SizedBox(height: 8.h),
                Obx(() {
                  final userController = Get.find<UserController>();
                  return Text(
                    userController.userEmail.value,
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      color: Colors.white70,
                    ),
                  );
                }),
                SizedBox(height: 20.h),
                ElevatedButton.icon(
                  onPressed: () => Get.to(() => const EditProfileView()),
                  icon: Icon(Icons.edit, size: 16.sp, color: AppColor.textHint),
                  label: Text(
                    'Edit Profile',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: AppColor.textHint,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    side: BorderSide(color: AppColor.textHint, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    minimumSize: Size(0, 48.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 102.w,
                      vertical: 14.h,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(top: 30.h, bottom: 30.h),
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      Text(
                        'General',
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Expanded(child: _divider()),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                _buildSettingsTile(
                  icon: SvgPicture.asset(
                    'assets/icon/bell.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColor.textHint,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: 'Notification Settings',
                  hasArrow: true,
                  onTap: () => Get.to(() => NotificationSettingsView()),
                ),
                _divider(),
                _buildSettingsTile(
                  icon: SvgPicture.asset(
                    'assets/icon/security.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColor.textHint,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: 'Security',
                  hasArrow: true,
                  onTap: () => Get.to(() => SecurityView()),
                ),
                _divider(),
                _buildSettingsTile(
                  icon: SvgPicture.asset(
                    'assets/icon/invoice.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColor.textHint,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: 'Invoice',
                  hasArrow: true,
                  onTap: () => Get.to(() => const InvoiceView()),
                ),
                _divider(),
                _buildSettingsTile(
                  icon: SvgPicture.asset(
                    'assets/icon/lux.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColor.textHint,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: 'Subscription',
                  hasArrow: true,
                  onTap: () => Get.to(() => const SubscriptionPage()),
                ),
                _divider(),
                _buildSettingsTile(
                  icon: SvgPicture.asset(
                    'assets/icon/language.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColor.textHint,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: 'Language Selection',
                  hasArrow: true,
                  onTap: () => Get.to(() => LanguagePage()),
                ),
                _divider(),
                _buildSettingsTile(
                  icon: SvgPicture.asset(
                    'assets/icon/card.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColor.textHint,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: 'Transection History',
                  hasArrow: true,
                  onTap: () => Get.to(() => TransactionHistoryView()),
                ),
                _divider(),
                SizedBox(height: 20.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      Text(
                        'About',
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Expanded(child: _divider()),
                    ],
                  ),
                ),
                _buildSettingsTile(
                  icon: SvgPicture.asset(
                    'assets/icon/help.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColor.textHint,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: 'About Us',
                  hasArrow: true,
                  onTap: () => Get.to(() => AboutUsView()),
                ),
                _divider(),
                _buildSettingsTile(
                  icon: SvgPicture.asset(
                    'assets/icon/ask.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColor.textHint,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: 'Help & Support',
                  hasArrow: true,
                  onTap: () => Get.to(() => HelpSupportGeneralView()),
                ),
                _divider(),
                _buildSettingsTile(
                  icon: SvgPicture.asset(
                    'assets/icon/logout.svg',
                    width: 24.w,
                    height: 24.w,
                    colorFilter: const ColorFilter.mode(
                      AppColor.redtext,
                      BlendMode.srcIn,
                    ),
                  ),
                  title: 'Logout',
                  onTap: () {
                    Get.defaultDialog(
                      title: 'Logout',
                      middleText: 'Are you sure you want to logout?',
                      textCancel: 'Cancel',
                      textConfirm: 'Logout',
                      confirmTextColor: AppColor.whiteColor,
                      cancelTextColor: AppColor.whiteColor,
                      onConfirm: () async {
                        final authService = AuthService();

                        // Sign out from Google and Firebase to ensure account picker appears next time
                        try {
                          await GoogleSignIn().signOut();
                          await FirebaseAuth.instance.signOut();
                        } catch (e) {
                          print("Error signing out from Google/Firebase: $e");
                        }

                        await authService.logout().then((value) {
                          // Clear user controller state
                          Get.find<UserController>().clearUserProfile();

                          Get.snackbar(
                            "Success",
                            "Logged out successfully",
                            backgroundColor: AppColor.greenColor,
                            colorText: AppColor.whiteColor,
                          );
                          Get.offAllNamed('/login');
                        });
                      },
                    );
                  },
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required Widget icon,
    required String title,
    Widget? trailing,
    bool hasArrow = false,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      leading: SizedBox(width: 28.w, height: 28.w, child: icon),
      title: Text(
        title,
        style: GoogleFonts.inter(
          color: Colors.white,
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing:
          trailing ??
          (hasArrow
              ? Icon(Icons.chevron_right, color: Colors.white54, size: 24.w)
              : null),
      onTap: onTap,
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 0.5,
      color: Colors.white12,
      indent: 12.w,
      endIndent: 10.w,
    );
  }

  Widget _buildNetworkAvatar(String url) {
    if (url.isEmpty || url == "null") return _buildDefaultAvatar();
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(),
    );
  }

  Widget _buildDefaultAvatar() {
    return Center(
      child: SvgPicture.asset(
        "assets/icon/person.svg",
        width: 40.w,
        height: 40.w,
        colorFilter: ColorFilter.mode(
          AppColor.textHint.withOpacity(0.75),
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
