// import 'package:get/get.dart';
// import 'package:Z99/core/services/auth_service.dart';
// import 'package:Z99/core/services/storage_service.dart';

// class UserController extends GetxController {
//   final AuthService _authService = AuthService();
//   RxString firebaseUid = "".obs;
//   var userId = 0.obs;
//   var firstName = "".obs;
//   var lastName = "".obs;
//   var avatarUrl = "".obs;
//   var credits = 0.obs;
//   var isLoading = false.obs;
//   var userName = "".obs;
//   var userEmail = "".obs;
//   var isSubscribed = false.obs;

//   @override
//   void onInit() {
//     super.onInit();
//     _loadIdentityAndFetch();
//   }

//   Future<void> _loadIdentityAndFetch() async {
//     final storage = StorageService();
//     final storedId = await storage.getUserId();
//     final storedEmail = await storage.getUserEmail();

//     if (storedId != null) userId.value = int.tryParse(storedId) ?? 0;
//     if (storedEmail != null) userEmail.value = storedEmail;

//     await fetchUserProfile();
//   }

//   Future<void> fetchUserProfile() async {
//     isLoading.value = true;
//     try {
//       final response = await _authService.getCurrentUser();
//       if (response.success && response.data != null) {
//         dynamic responseData = response.data;
//         Map<String, dynamic>? data;

//         // Ensure we have current user info (from storage if not in memory)
//         if (userId.value == 0 || userEmail.value.isEmpty) {
//           final storage = StorageService();
//           final storedId = await storage.getUserId();
//           final storedEmail = await storage.getUserEmail();
//           if (storedId != null) userId.value = int.tryParse(storedId) ?? 0;
//           if (storedEmail != null) userEmail.value = storedEmail;
//         }

//         if (responseData is List) {
//           if (userId.value != 0 || userEmail.value.isNotEmpty) {
//             // Precise matching logic for list responses
//             for (var item in responseData) {
//               final String? eUser = item['user']?.toString();
//               final String? eEmail = item['user_details']?['email']?.toString();
//               final String? eDetailsId = item['user_details']?['id']
//                   ?.toString();

//               if ((userId.value != 0 &&
//                       (eUser == userId.value.toString() ||
//                           eDetailsId == userId.value.toString())) ||
//                   (userEmail.value.isNotEmpty && eEmail == userEmail.value)) {
//                 data = item;
//                 break;
//               }
//             }
//             // Fallback to last item if no match found but it's likely ours
//             if (data == null && responseData.isNotEmpty)
//               data = responseData.last;
//           } else if (responseData.isNotEmpty) {
//             data = responseData.last;
//           }
//         } else if (responseData is Map<String, dynamic>) {
//           data = responseData;
//         }

//         if (data == null) return;

//         // Update ID if missing
//         if (userId.value == 0 && data.containsKey('user')) {
//           userId.value = int.tryParse(data['user'].toString()) ?? 0;
//         }

//         // Deep extract names and filter out "null" strings
//         var details = data['user_details'] ?? {};

//         String fName =
//             (data['first_name']?.toString() ??
//                     details['first_name']?.toString() ??
//                     "")
//                 .trim();
//         String lName =
//             (data['last_name']?.toString() ??
//                     details['last_name']?.toString() ??
//                     "")
//                 .trim();

//         firstName.value = (fName == "null" || fName == "null null")
//             ? ""
//             : fName;
//         lastName.value = (lName == "null" || lName == "null null") ? "" : lName;

//         final rawAvatar =
//             (data['avatar']?.toString() ?? details['avatar']?.toString() ?? "")
//                 .trim();
//         avatarUrl.value = (rawAvatar == "null" || rawAvatar.isEmpty)
//             ? ""
//             : rawAvatar;

//         // Update userName for display
//         String constructedName = "${firstName.value} ${lastName.value}".trim();
//         userName.value = constructedName;

//         if (userName.value.isEmpty || userName.value == "null") {
//           String uName =
//               (details['username']?.toString() ??
//                       data['username']?.toString() ??
//                       "")
//                   .trim();
//           userName.value = (uName == "null") ? "" : uName;
//         }

//         // Final fallback for Profile UI to avoid empty "User Name"
//         if (userName.value.isEmpty || userName.value == "null") {
//           String emailFallback =
//               (details['email']?.toString() ?? data['email']?.toString() ?? "")
//                   .trim();
//           userName.value = (emailFallback == "null" || emailFallback.isEmpty)
//               ? "User"
//               : emailFallback;
//         }

//         final rawEmail =
//             (details['email']?.toString() ?? data['email']?.toString() ?? "")
//                 .trim();
//         if (rawEmail.isNotEmpty && rawEmail != "null") {
//           userEmail.value = rawEmail;
//         }

//         final rawSubscribed =
//             details['subscribed'] ??
//             details['is_subscribed'] ??
//             data['is_subscribed'];
//         if (rawSubscribed != null) {
//           isSubscribed.value =
//               rawSubscribed == true ||
//               rawSubscribed.toString().toLowerCase() == 'true';
//         }

//         // Baseline/Fallback: Extract credits from profile details if available
//         final fallbackCredits =
//             details['credits'] ??
//             details['credits_balance'] ??
//             details['words'] ??
//             data['credits'] ??
//             data['credits_balance'] ??
//             0;
//         final parsedFallback =
//             double.tryParse(fallbackCredits.toString())?.toInt() ?? 0;
//         if (parsedFallback > 0 || credits.value == 0) {
//           credits.value = parsedFallback;
//         }

//         // Fetch credits FROM THE NEW DEDICATED ENDPOINT as requested
//         // This will overwrite the fallback with the freshest data
//         await fetchUserCredits();
//       }
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   Future<void> fetchUserCredits() async {
//     try {
//       final response = await _authService.getCreditAccount();
//       if (response.success && response.data != null) {
//         dynamic rawData = response.data;
//         Map<String, dynamic>? data;

//         if (rawData is List && rawData.isNotEmpty) {
//           data = rawData.first;
//         } else if (rawData is Map<String, dynamic>) {
//           data = rawData;
//         }

//         if (data != null) {
//           final rawCredits =
//               data['credits'] ??
//               data['credits_balance'] ??
//               data['balance'] ??
//               data['credit'] ??
//               data['credit_balance'] ??
//               data['words'] ??
//               0;
//           credits.value = double.tryParse(rawCredits.toString())?.toInt() ?? 0;
//         }
//       }
//     } catch (e) {
//       print("Error fetching credits: $e");
//     }
//   }

//   void updateCredits(int newBalance) {
//     credits.value = newBalance;
//   }

//   void clearUserProfile() {
//     userId.value = 0;
//     firstName.value = "";
//     lastName.value = "";
//     avatarUrl.value = "";
//     credits.value = 0;
//     userName.value = "";
//     userEmail.value = "";
//     isSubscribed.value = false;
//     firebaseUid.value = "";
//   }
// }

import 'package:get/get.dart';
import 'package:Z99/core/services/auth_service.dart';
import 'package:Z99/core/services/storage_service.dart';

class UserController extends GetxController {
  final AuthService _authService = AuthService();
  RxString firebaseUid = "".obs;
  var userId = 0.obs;
  var firstName = "".obs;
  var lastName = "".obs;
  var avatarUrl = "".obs;
  var localAvatarPath = "".obs; // For immediate local preview
  var credits = 0.obs;
  var isLoading = false.obs;
  var userName = "".obs;
  var userEmail = "".obs;
  var isSubscribed = false.obs;

  @override
  void onInit() {
    super.onInit();

    // Ensure reload always runs (fix hot-restart race issue)
    Future.delayed(Duration.zero, () {
      _loadIdentityAndFetch();
    });
  }

  Future<void> _loadIdentityAndFetch() async {
    final storage = StorageService();
    localAvatarPath.value = await storage.readString('local_avatar_path') ?? "";
    final storedId = await storage.getUserId();
    final storedEmail = await storage.getUserEmail();

    if (storedId != null) userId.value = int.tryParse(storedId) ?? 0;
    if (storedEmail != null) userEmail.value = storedEmail;

    // Load extended profile data for immediate UI update
    final storedFirstName = await storage.getFirstName();
    final storedLastName = await storage.getLastName();
    final storedUserName = await storage.getUserName();
    final storedAvatar = await storage.getUserAvatar();
    final storedCredits = await storage.getUserCredits();
    final storedSub = await storage.getIsSubscribed();

    if (storedFirstName != null) firstName.value = storedFirstName;
    if (storedLastName != null) lastName.value = storedLastName;
    if (storedUserName != null) userName.value = storedUserName;
    if (storedAvatar != null) avatarUrl.value = storedAvatar;
    if (storedCredits != null) credits.value = int.tryParse(storedCredits) ?? 0;
    if (storedSub != null) isSubscribed.value = storedSub == 'true';

    // Fetch fresh data in background
    await fetchUserProfile();
  }

  Future<void> fetchUserProfile() async {
    isLoading.value = true;
    try {
      final response = await _authService.getCurrentUser();
      if (response.success && response.data != null) {
        dynamic responseData = response.data;
        Map<String, dynamic>? data;

        // Ensure identity is loaded
        if (userId.value == 0 || userEmail.value.isEmpty) {
          final storage = StorageService();
          final storedId = await storage.getUserId();
          final storedEmail = await storage.getUserEmail();
          if (storedId != null) userId.value = int.tryParse(storedId) ?? 0;
          if (storedEmail != null) userEmail.value = storedEmail;
        }

        // ---------- SAFER LIST MATCHING ----------
        if (responseData is List) {
          for (var item in responseData) {
            final String? eUser = item['user']?.toString();
            final String? eEmail = item['user_details']?['email']?.toString();
            final String? eDetailsId = item['user_details']?['id']?.toString();

            if ((userId.value != 0 &&
                    (eUser == userId.value.toString() ||
                        eDetailsId == userId.value.toString())) ||
                (userEmail.value.isNotEmpty && eEmail == userEmail.value)) {
              data = item;
              break;
            }
          }

          // fallback: use last item if API structure changes
          if (data == null && responseData.isNotEmpty) {
            data = responseData.last;
          }
        } else if (responseData is Map<String, dynamic>) {
          data = responseData;
        }

        if (data == null) return;

        // Update ID if missing
        if (userId.value == 0 && data.containsKey('user')) {
          userId.value = int.tryParse(data['user'].toString()) ?? 0;
        }

        var details = data['user_details'] ?? {};

        // ---------- NAME EXTRACTION ----------
        String fName =
            (data['first_name']?.toString() ??
                    details['first_name']?.toString() ??
                    "")
                .trim();
        String lName =
            (data['last_name']?.toString() ??
                    details['last_name']?.toString() ??
                    "")
                .trim();

        firstName.value = (fName == "null" || fName == "null null")
            ? ""
            : fName;
        lastName.value = (lName == "null" || lName == "null null") ? "" : lName;

        final rawAvatar =
            (data['avatar']?.toString() ?? details['avatar']?.toString() ?? "")
                .trim();
        avatarUrl.value = (rawAvatar == "null" || rawAvatar.isEmpty)
            ? ""
            : rawAvatar;

        // ---------- USERNAME ----------
        String constructedName = "${firstName.value} ${lastName.value}".trim();
        userName.value = constructedName;

        if (userName.value.isEmpty || userName.value == "null") {
          String uName =
              (details['username']?.toString() ??
                      data['username']?.toString() ??
                      "")
                  .trim();
          userName.value = (uName == "null") ? "" : uName;
        }

        final rawEmail =
            (details['email']?.toString() ?? data['email']?.toString() ?? "")
                .trim();
        if (rawEmail.isNotEmpty && rawEmail != "null") {
          userEmail.value = rawEmail;
        }

        // ---------- FINAL SAFE FALLBACK ----------
        if (userName.value.isEmpty || userName.value == "null") {
          userName.value = userEmail.value.isNotEmpty
              ? userEmail.value
              : "User";
        }

        // ---------- SUBSCRIPTION ----------
        final rawSubscribed =
            data['subscription'] ??
            data['is_subscribed'] ??
            data['subscribed'] ??
            details['subscription'] ??
            details['is_subscribed'] ??
            details['subscribed'];

        if (rawSubscribed != null) {
          isSubscribed.value =
              rawSubscribed == true ||
              rawSubscribed.toString().toLowerCase() == 'true';
        } else {
          // If no subscription field found, keep current or default to false
          // but if we are in this block, we should probably check if it was missing or just null
        }

        // ---------- CREDITS FALLBACK ----------
        final rawCreditsVal =
            data['credits_balance'] ??
            data['credits'] ??
            details['credits_balance'] ??
            details['credits'] ??
            details['words'];

        if (rawCreditsVal != null) {
          credits.value =
              double.tryParse(rawCreditsVal.toString())?.toInt() ?? 0;
        }

        // ---------- DEDICATED CREDIT ENDPOINT ----------
        await fetchUserCredits();

        // ---------- SYNC TO PERMANENT STORAGE ----------
        await _saveToStorage();
      }
    } catch (e) {
      print("Error fetching user profile: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchUserCredits() async {
    try {
      final response = await _authService.getCreditAccount();
      if (response.success && response.data != null) {
        dynamic rawData = response.data;
        Map<String, dynamic>? data;

        if (rawData is List && rawData.isNotEmpty) {
          data = rawData.first;
        } else if (rawData is Map<String, dynamic>) {
          data = rawData;
        }

        if (data != null) {
          final rawCredits =
              data['credits'] ??
              data['credits_balance'] ??
              data['balance'] ??
              data['credit'] ??
              data['credit_balance'] ??
              data['words'] ??
              0;

          credits.value = double.tryParse(rawCredits.toString())?.toInt() ?? 0;
          await _saveToStorage();
        }
      }
    } catch (e) {
      print("Error fetching credits: $e");
    }
  }

  void updateCredits(int newBalance) {
    credits.value = newBalance;
  }

  Future<void> _saveToStorage() async {
    try {
      final storage = StorageService();
      await storage.saveUserData(
        userId: userId.value,
        email: userEmail.value,
        firstName: firstName.value,
        lastName: lastName.value,
        userName: userName.value,
        avatarUrl: avatarUrl.value,
        credits: credits.value,
        isSubscribed: isSubscribed.value,
      );
    } catch (e) {
      print("DEBUG: Error persisting user profile: $e");
    }
  }

  void clearUserProfile() {
    userId.value = 0;
    firstName.value = "";
    lastName.value = "";
    avatarUrl.value = "";
    credits.value = 0;
    userName.value = "";
    userEmail.value = "";
    isSubscribed.value = false;
    firebaseUid.value = "";

    // Also clear storage
    StorageService().clearAll();
  }
}
