import 'package:flutter/material.dart';

class SharedChatController {
  final TextEditingController textController = TextEditingController();
  final FocusNode focusNode = FocusNode();

  void dispose() {
    textController.dispose();
    focusNode.dispose();
  }
}
