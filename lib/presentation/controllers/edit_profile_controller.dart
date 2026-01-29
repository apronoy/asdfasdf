import 'dart:io';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/auth_service.dart';
import 'user_controller.dart';
import '../../core/services/storage_service.dart';

class EditProfileController extends GetxController {
  final UserController userController = Get.find<UserController>();
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  var imageFile = Rxn<File>();
  var isSaving = false.obs;
  final List<Worker> _workers = [];

  @override
  void onInit() {
    super.onInit();
    firstNameController.text = userController.firstName.value;
    lastNameController.text = userController.lastName.value;
    emailController.text = userController.userEmail.value;

    _workers.add(
      ever(userController.firstName, (String val) {
        if (firstNameController.text.isEmpty && val.isNotEmpty)
          firstNameController.text = val;
      }),
    );
    _workers.add(
      ever(userController.lastName, (String val) {
        if (lastNameController.text.isEmpty && val.isNotEmpty)
          lastNameController.text = val;
      }),
    );
    _workers.add(
      ever(userController.userEmail, (String val) {
        if (emailController.text.isEmpty && val.isNotEmpty)
          emailController.text = val;
      }),
    );

    userController.fetchUserProfile();
  }

  @override
  void onClose() {
    for (var worker in _workers) worker.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    super.onClose();
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      imageFile.value = File(image.path);
    }
  }

  Future<void> saveProfile() async {
    isSaving.value = true;

    final String? pickedPath = imageFile.value?.path;
    if (pickedPath != null) {
      userController.localAvatarPath.value = pickedPath;
      await StorageService().writeString('local_avatar_path', pickedPath);
    }

    final result = await _authService.updateProfile(
      userId: userController.userId.value,
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      avatarPath: pickedPath,
    );

    isSaving.value = false;

    if (result.success) {
      userController.firstName.value = firstNameController.text.trim();
      userController.lastName.value = lastNameController.text.trim();
      userController.userName.value =
          "${userController.firstName.value} ${userController.lastName.value}"
              .trim();

      Get.snackbar(
        "Success",
        "Successfully updated the profile",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );

      // Still fetch in background to sync with server, but local is already updated
      userController.fetchUserProfile();

      Future.delayed(const Duration(milliseconds: 1000), () => Get.back());
    } else {
      Get.snackbar(
        "Error",
        result.message ?? "Failed to update profile",
        backgroundColor: Colors.red.withOpacity(0.7),
        colorText: Colors.white,
      );
    }
  }
}
