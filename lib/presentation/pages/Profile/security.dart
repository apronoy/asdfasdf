import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:Z99/theams/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/auth_service.dart';
import '../../controllers/user_controller.dart';
import '../auth/otp/otp_verify_view.dart';

class SecurityView extends StatelessWidget {
  const SecurityView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Security',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: GlassBackground(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
            children: [
              // Login & Authentication Section
              SizedBox(height: 12.h),

              Container(
                padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                    width: 0.5,
                  ),
                ),
                child: Column(
                  children: [
                    _buildSectionTitle('Login & Authentication'),
                    SizedBox(height: 12.h),
                    // Change Password
                    _buildButtonTile(
                      title: 'Change Password',
                      onTap: () async {
                        final userController = Get.find<UserController>();
                        final email = userController.userEmail.value;

                        if (email.isEmpty) {
                          Get.snackbar("Error", "User email not found");
                          return;
                        }

                        // show loading
                        Get.dialog(
                          const Center(child: CircularProgressIndicator()),
                          barrierDismissible: false,
                        );

                        final authService = AuthService();
                        final result = await authService.forgotPassword(
                          email: email,
                        );

                        // hide loading
                        if (Get.isDialogOpen ?? false) Get.back();

                        if (result.success) {
                          Get.snackbar(
                            "Success",
                            result.data?['message'] ??
                                "Secret code sent to your email",
                          );
                          Get.to(() => OtpVerifyView(email: email));
                        } else {
                          Get.snackbar(
                            "Error",
                            result.message ?? "Failed to send secret code",
                          );
                        }
                      },
                    ),
                    SizedBox(height: 20.h),

                    // // Two-Factor Authentication (2FA)
                    // _buildToggleTile(
                    //   title: 'Two-Factor Authentication (2FA)',
                    //   value: false,
                    //   onChanged: (val) {},
                    // ),

                    // SizedBox(height: 10.h),

                    // // Biometric Login
                    // _buildToggleTile(
                    //   title: 'Biometric Login',
                    //   value: true,
                    //   onChanged: (val) {},
                    // ),
                  ],
                ),
              ),

              SizedBox(height: 24.h),

              // Delete Account Section
              Container(
                padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                    width: 0.5,
                  ),
                ),
                child: Column(
                  children: [
                    _buildSectionTitle('Delete Account'),
                    SizedBox(height: 12.h),
                    // Request Account Deletion Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => AlertDialog(
                              title: const Text('Confirm Deletion'),
                              content: const Text(
                                'Do you want to delete this account? This action is irreversible.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                  ),
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Confirm'),
                                ),
                              ],
                            ),
                          );

                          if (confirmed == true) {
                            // show loading
                            Get.dialog(
                              Center(child: CircularProgressIndicator()),
                              barrierDismissible: false,
                            );
                            final authService = AuthService();
                            final result = await authService.deleteAccount();
                            // hide loading
                            if (Get.isDialogOpen ?? false) Get.back();

                            if (result.success) {
                              // sign out of Google/Firebase if used
                              try {
                                await GoogleSignIn().signOut();
                                await FirebaseAuth.instance.signOut();
                              } catch (_) {}

                              Get.snackbar('Success', 'Account deleted');
                              // navigate to login
                              Get.offAllNamed('/login');
                            } else {
                              Get.snackbar(
                                'Error',
                                result.message ?? 'Failed to delete account',
                              );
                            }
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent.withOpacity(.85),
                          side: BorderSide(color: AppColor.redtext),
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'Request Account Deletion',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Warning Text
                    Text(
                      'Warning: This action is irreversible.',
                      style: TextStyle(
                        color: AppColor.whiteColor.withOpacity(0.19),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppColor.whiteColor,
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.left,
        ),
      ],
    );
  }

  Widget _buildButtonTile({
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: AppColor.textHint),
          borderRadius: BorderRadius.circular(12.r),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: const TextStyle(
            color: AppColor.textHint,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
