import 'dart:async';
import 'dart:io';
import 'package:Z99/presentation/controllers/chat_controller.dart';
import 'package:flutter/painting.dart';
import 'package:Z99/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/routes/app_pages.dart';
import 'core/services/translation_service.dart';
import 'presentation/controllers/language_controller.dart';
import 'presentation/controllers/user_controller.dart';
import 'theams/app_color.dart';

class _DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (cert, host, port) {
        if (host.contains('ngrok')) {
          return true;
        }
        return false;
      };
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  PaintingBinding.instance.imageCache.maximumSize = 100;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 50 * 1024 * 1024;

  if (const String.fromEnvironment('ENVIRONMENT') == 'production' ||
      !const bool.fromEnvironment('DEBUG', defaultValue: true)) {
  } else {
    HttpOverrides.global = _DevHttpOverrides();
  }

  final storage = FlutterSecureStorage();

  final Future<FirebaseApp> _fbInitFuture = Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final Future<String?> _savedLangFuture = storage.read(
    key: 'selected_language',
  );

  await _fbInitFuture;
  final String? savedLanguage = await _savedLangFuture;

  final Map<String, Locale> languageMap = {
    'English': const Locale('en', 'US'),
    'Mandarin Chinese': const Locale('zh', 'CN'),
    'Hindi': const Locale('hi', 'IN'),
    'Spanish': const Locale('es', 'ES'),
    'Arabic': const Locale('ar', 'SA'),
    'French': const Locale('fr', 'FR'),
    'Bengali': const Locale('bn', 'BD'),
    'Portuguese': const Locale('pt', 'PT'),
    'Russian': const Locale('ru', 'RU'),
    'Urdu': const Locale('ur', 'PK'),
    'Indonesian': const Locale('id', 'ID'),
    'German': const Locale('de', 'DE'),
    'Japanese': const Locale('ja', 'JP'),
    'Marathi': const Locale('mr', 'IN'),
    'Telugu': const Locale('te', 'IN'),
    'Turkish': const Locale('tr', 'TR'),
    'Tamil': const Locale('ta', 'IN'),
    'Vietnamese': const Locale('vi', 'VN'),
    'Cantonese': const Locale('zh', 'HK'),
    'Swahili': const Locale('sw', 'KE'),
  };

  final Locale initialLocale =
      languageMap[savedLanguage] ?? const Locale('en', 'US');

  scheduleMicrotask(() {
    Get.put(ChatController(), permanent:  true);
    Get.put(LanguageController(), permanent: true);
    Get.put(UserController(), permanent: true);
  });

  runApp(
    ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (_, __) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Tiny App',
        locale: initialLocale,
        fallbackLocale: const Locale('en', 'US'),
        translations: TranslationService(),
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          fontFamily: "Inter",
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            actionsIconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  Brightness.light, // White icons on Android
              statusBarBrightness: Brightness.dark, // White icons on iOS
            ),
          ),
          colorScheme: ColorScheme.dark(
            primary: AppColor.redtext,
            onPrimary: Colors.white,
            secondary: AppColor.blueLiteColor,
          ),
        ),

        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          fontFamily: "Inter",
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            actionsIconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  Brightness.light, // White icons on Android
              statusBarBrightness: Brightness.dark, // White icons on iOS
            ),
          ),
          colorScheme: ColorScheme.dark(
            primary: AppColor.redtext,
            secondary: AppColor.blueLiteColor,
          ),
        ),
        initialRoute: AppPages.initial,
        getPages: AppPages.routes,
      ),
    ),
  );
}
