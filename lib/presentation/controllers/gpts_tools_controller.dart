import 'package:get/get.dart';
import 'package:flutter/material.dart';

class GptsToolsController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  var selectedCategory = 'All'.obs;

  final List<String> categories = [
    'All',
    'Writing',
    'Coding',
    'Business',
    'Image',
    'Productivity',
  ];

  final List<Map<String, dynamic>> tools = [
    {
      'icon': "assets/icon/gt3.svg",
      'title': 'Content Writer Pro',
      'description':
          'Create engaging blog posts, articles, and marketing copy with AI assistance',
      'color': Colors.white.withOpacity(.21),
    },
    {
      'icon': "assets/icon/gt2.svg",
      'title': 'Code Assistant Hub',
      'description':
          'Debug, optimize and write clean code in multiple programming languages',
      'color': Colors.white.withOpacity(.21),
    },
    {
      'icon': "assets/icon/gt1.svg",
      'title': 'Image Creator',
      'description':
          'Generate stunning AI images and artwork from text descriptions',
      'color': Colors.white.withOpacity(.21),
    },
    {
      'icon': "assets/icon/gt1.svg",
      'title': 'Business Strategist',
      'description':
          'Get expert advice for business plans, marketing & growth strategies',
      'color': Colors.white.withOpacity(.21),
    },
  ];

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
