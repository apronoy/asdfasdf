import 'package:get/get.dart';
import 'package:flutter/material.dart';

class SpeechGeneratorController extends GetxController {
  final TextEditingController textController = TextEditingController();

  var voice = "Voice.Woman".obs;
  var speed = 1.0.obs;
  var volume = 1.0.obs;
  var pitch = 1.0.obs;
  var emotion = "Happy".obs;
  var englishNormalization = true.obs;

  var sampleRate = RxnString();
  var bitrate = RxnString();
  var channel = RxnString();
  var format = RxnString();
  var languageBoost = RxnString();

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }

  void generateSpeech(BuildContext context, Function(String text) onSuccess) {
    if (textController.text.trim().isEmpty) return;
    onSuccess(textController.text);
  }
}
