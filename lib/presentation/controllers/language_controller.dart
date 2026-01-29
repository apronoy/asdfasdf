import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';

class LanguageController extends GetxController {
  final storage = const FlutterSecureStorage();

  var selectedIndex = (-1).obs;
  var isLanguageSelected = false.obs;

  final List<String> languages = [
    'English',
    'Mandarin Chinese',
    'Hindi',
    'Spanish',
    'Arabic',
    'French',
    'Bengali',
    'Portuguese',
    'Russian',
    'Urdu',
    'Indonesian',
    'German',
    'Japanese',
    'Marathi',
    'Telugu',
    'Turkish',
    'Tamil',
    'Vietnamese',
    'Cantonese',
    'Swahili',
  ];

  final Map<String, Locale> languageMap = {
    'English': Locale('en', 'US'),
    'Mandarin Chinese': Locale('zh', 'CN'),
    'Hindi': Locale('hi', 'IN'),
    'Spanish': Locale('es', 'ES'),
    'Arabic': Locale('ar', 'SA'),
    'French': Locale('fr', 'FR'),
    'Bengali': Locale('bn', 'BD'),
    'Portuguese': Locale('pt', 'PT'),
    'Russian': Locale('ru', 'RU'),
    'Urdu': Locale('ur', 'PK'),
    'Indonesian': Locale('id', 'ID'),
    'German': Locale('de', 'DE'),
    'Japanese': Locale('ja', 'JP'),
    'Marathi': Locale('mr', 'IN'),
    'Telugu': Locale('te', 'IN'),
    'Turkish': Locale('tr', 'TR'),
    'Tamil': Locale('ta', 'IN'),
    'Vietnamese': Locale('vi', 'VN'),
    'Cantonese': Locale('zh', 'HK'),
    'Swahili': Locale('sw', 'KE'),
  };

  @override
  void onInit() {
    super.onInit();
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final saved = await storage.read(key: 'selected_language');
    if (saved != null && languageMap.containsKey(saved)) {
      selectedIndex.value = languages.indexOf(saved);
      isLanguageSelected.value = true;
      Get.updateLocale(languageMap[saved]!);
    }
  }

  void selectLanguage(int index) {
    selectedIndex.value = index;
    isLanguageSelected.value = true;
  }

  Future<void> saveLanguageAndContinue() async {
    final selectedLang = languages[selectedIndex.value];
    await storage.write(key: 'selected_language', value: selectedLang);
    Get.updateLocale(languageMap[selectedLang]!);
  }
}
