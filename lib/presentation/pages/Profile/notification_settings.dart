import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../theams/app_color.dart'; // Your color file
import '../../../core/services/storage_service.dart';

class NotificationSettingsController extends GetxController {
  // Toggle states (RxBool for reactivity)
  var smartChatSuggestions = true.obs;
  var chatReminders = true.obs;
  var newFeaturesUpdates = true.obs;
  var dailyTipsInsights = false.obs;
  var subscriptionAlerts = true.obs;
  var securityAlerts = true.obs;
  var sound = true.obs;
  var vibration = true.obs;

  // Dropdown value (RxString)
  var notificationFrequency = 'Instantly'.obs;

  // Storage keys
  static const _kSmartChat = 'notif_smart_chat_suggestions';
  static const _kChatReminders = 'notif_chat_reminders';
  static const _kNewFeatures = 'notif_new_features_updates';
  static const _kDailyTips = 'notif_daily_tips_insights';
  static const _kSubscriptionAlerts = 'notif_subscription_alerts';
  static const _kSecurityAlerts = 'notif_security_alerts';
  static const _kSound = 'notif_sound';
  static const _kVibration = 'notif_vibration';
  static const _kFrequency = 'notif_frequency';

  final StorageService _storage = StorageService();

  @override
  void onInit() {
    super.onInit();
    _loadSettings();

    // Persist changes whenever a value updates
    ever(smartChatSuggestions, (val) => _storage.writeBool(_kSmartChat, val));
    ever(chatReminders, (val) => _storage.writeBool(_kChatReminders, val));
    ever(newFeaturesUpdates, (val) => _storage.writeBool(_kNewFeatures, val));
    ever(dailyTipsInsights, (val) => _storage.writeBool(_kDailyTips, val));
    ever(
      subscriptionAlerts,
      (val) => _storage.writeBool(_kSubscriptionAlerts, val),
    );
    ever(securityAlerts, (val) => _storage.writeBool(_kSecurityAlerts, val));
    ever(sound, (val) => _storage.writeBool(_kSound, val));
    ever(vibration, (val) => _storage.writeBool(_kVibration, val));
    ever(
      notificationFrequency,
      (val) => _storage.writeString(_kFrequency, val),
    );
  }

  Future<void> _loadSettings() async {
    try {
      final s1 = await _storage.readBool(_kSmartChat);
      if (s1 != null) smartChatSuggestions.value = s1;

      final s2 = await _storage.readBool(_kChatReminders);
      if (s2 != null) chatReminders.value = s2;

      final s3 = await _storage.readBool(_kNewFeatures);
      if (s3 != null) newFeaturesUpdates.value = s3;

      final s4 = await _storage.readBool(_kDailyTips);
      if (s4 != null) dailyTipsInsights.value = s4;

      final s5 = await _storage.readBool(_kSubscriptionAlerts);
      if (s5 != null) subscriptionAlerts.value = s5;

      final s6 = await _storage.readBool(_kSecurityAlerts);
      if (s6 != null) securityAlerts.value = s6;

      final s7 = await _storage.readBool(_kSound);
      if (s7 != null) sound.value = s7;

      final s8 = await _storage.readBool(_kVibration);
      if (s8 != null) vibration.value = s8;

      final freq = await _storage.readString(_kFrequency);
      if (freq != null && freq.isNotEmpty) notificationFrequency.value = freq;
    } catch (e) {
      // ignore load errors
    }
  }

  // You can add methods here if needed in the future
}

class NotificationSettingsView extends StatelessWidget {
  const NotificationSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller (Get.put creates it if not exists)
    final NotificationSettingsController controller = Get.put(
      NotificationSettingsController(),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notification Settings',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: GlassBackground(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            children: [
              // Section 1: Chat & AI Interaction
              _buildSectionTitle('Chat & AI Interaction'),
              SizedBox(height: 12.h),
              _buildToggleTile(
                title: 'Smart Chat Suggestions',
                value: controller.smartChatSuggestions,
              ),
              _divider(),
              _buildToggleTile(
                title: 'Chat Reminders',
                value: controller.chatReminders,
              ),
              _divider(),
              _buildToggleTile(
                title: 'New AI Features & Updates',
                value: controller.newFeaturesUpdates,
              ),
              _divider(),

              SizedBox(height: 32.h),

              // Section 2: App Activity
              _buildSectionTitle('App Activity'),
              SizedBox(height: 12.h),
              _buildToggleTile(
                title: 'Daily Tips & Insights',
                value: controller.dailyTipsInsights,
              ),
              _divider(),
              _buildToggleTile(
                title: 'Subscription & Payment Alerts',
                value: controller.subscriptionAlerts,
              ),
              _divider(),
              _buildToggleTile(
                title: 'Security & Account Alerts',
                value: controller.securityAlerts,
              ),
              _divider(),
              SizedBox(height: 32.h),

              // Section 3: Customization Options
              _buildSectionTitle('Customization Options'),
              SizedBox(height: 12.h),

              // Notification Frequency Dropdown
              _buildDropdownTile(
                title: 'Notification Frequency',
                value: controller.notificationFrequency,
                items: ['Instantly', 'Hourly', 'Daily', 'Weekly'],
              ),
              _divider(),
              // Sound
              _buildToggleTile(title: 'Sound', value: controller.sound),
              _divider(),
              // Vibration
              _buildToggleTile(title: 'Vibration', value: controller.vibration),
              _divider(),
              // Do Not Disturb
              _buildClockTile(
                iconPath: 'assets/icons/do_not_disturb.svg',
                title: 'Do Not Disturb (Hours)',
              ),
              _divider(),

              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white,
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildToggleTile({required String title, required RxBool value}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          SizedBox(width: 16.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: Colors.white70, fontSize: 16.sp),
            ),
          ),
          Transform.scale(
            scale: .75,
            child: Obx(
              () => Switch(
                value: value.value,
                onChanged: (val) => value.value = val,
                activeColor: AppColor.whiteColor,
                activeTrackColor: AppColor.textHint,
                inactiveThumbColor: Colors.white60,
                inactiveTrackColor: Colors.white24,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownTile({
    required String title,
    required RxString value,
    required List<String> items,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          SizedBox(width: 16.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: Colors.white70, fontSize: 16.sp),
            ),
          ),
          Obx(
            () => Container(
              height: 34.h,

              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.sp),
                border: Border.all(color: AppColor.whiteColor),
              ),
              child: Padding(
                padding: EdgeInsets.only(right: 10.0.w, left: 16.w),
                child: DropdownButton<String>(
                  value: value.value,
                  underline: const SizedBox(),
                  dropdownColor: Colors.black87,
                  style: TextStyle(color: Colors.white70, fontSize: 16.sp),
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.white70,
                  ),
                  items: items.map((String item) {
                    return DropdownMenuItem<String>(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (val) => value.value = val!,
                ),
              ),
            ),
          ),
        ],
      ),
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
}

Widget _buildClockTile({required String iconPath, required String title}) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    child: Row(
      children: [
        SizedBox(width: 16.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(color: Colors.white70, fontSize: 16.sp),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.access_time, color: Colors.white70),
          onPressed: () async {
            await showTimePicker(
              context: Get.context!,
              initialTime: TimeOfDay.now(),
              builder: (context, child) {
                return Theme(
                  data: ThemeData.dark().copyWith(primaryColor: Colors.purple),
                  child: child!,
                );
              },
            );
            // Handle start/end time selection here if needed
          },
        ),
      ],
    ),
  );
}
