// lib/app/modules/home/controllers/home_controller.dart
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../data/models/target_model.dart';

class CalendarController extends GetxController {
  var selectedDate = DateTime.now().obs;

  var targets = <Target>[
    Target(
      title: "Fitness & Physical Health",
      subtitle: "Remaining Time: 12 Days",
      progress: 65,
      remainingDays: 12,
      image: "assets/fitness.png", // 👈 your PNG here
    ),
    Target(
      title: "Mental Stimulation & Learning",
      subtitle: "Remaining Time: 12 Days",
      progress: 65,
      remainingDays: 12,
      image: "assets/image/demo.png",
    ),
    Target(
      title: "Addiction Recovery & Healthy Habits",
      subtitle: "Remaining Time: 12 Days",
      progress: 45,
      remainingDays: 12,
      image: "assets/healthy.png",
    ),
  ].obs;

  String get monthYear => DateFormat('MMM yyyy').format(selectedDate.value);

  void nextMonth() {
    selectedDate.value = DateTime(
      selectedDate.value.year,
      selectedDate.value.month + 1,
      1,
    );
  }

  void previousMonth() {
    selectedDate.value = DateTime(
      selectedDate.value.year,
      selectedDate.value.month - 1,
      1,
    );
  }
}
