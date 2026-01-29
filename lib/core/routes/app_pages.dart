import 'package:Z99/presentation/pages/common/chat_model/tools_page.dart';
import 'package:Z99/presentation/pages/common/main_base/bottom_nav_bar.dart';
import 'package:Z99/presentation/pages/home/home_view.dart';
import 'package:Z99/presentation/pages/onboarding/onboarding_view.dart';
import 'package:get/get.dart';

import '../../presentation/pages/add/choose_creation_view.dart';
import '../../presentation/pages/add/model_selection_page.dart';
import '../../presentation/pages/auth/login/login_screen.dart';
import '../../presentation/pages/common/Coin/subscription_page.dart';
import '../../presentation/pages/auth/otp/otp_verify_view.dart';
import '../../presentation/pages/auth/activation/activation_view.dart';
import '../../presentation/pages/auth/sign_up/sign_up_screen.dart';
import '../../presentation/pages/common/Chat/chatview.dart';
import '../../presentation/pages/common/language.dart';
import '../../presentation/pages/splash/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = _Paths.SplashView;

  static final routes = [
    GetPage(name: _Paths.SplashView, page: () => SplashView()),
    GetPage(name: _Paths.ChatView, page: () => ChatView()),
    GetPage(
      name: _Paths.HomeView,
      page: () => HomeView(onChatInputTapped: () {}),
    ),
    GetPage(name: _Paths.CurvedBottomNavWidget, page: () => CurvedNavWrapper()),
    GetPage(name: _Paths.ChooseCreationView, page: () => ChooseCreationView()),
    GetPage(name: _Paths.LanguagePage, page: () => LanguagePage()),
    GetPage(name: Routes.OnboardingPage, page: () => OnboardingView()),
    GetPage(name: _Paths.LOGIN, page: () => LoginScreen()),
    GetPage(name: _Paths.SIGNUP, page: () => SignUpView()),
    GetPage(
      name: _Paths.OTP,
      page: () => OtpVerifyView(email: Get.arguments ?? ""),
    ),
    GetPage(
      name: _Paths.ACTIVATION,
      page: () => AccountActivationView(email: Get.arguments ?? ""),
    ),
    GetPage(name: _Paths.Tools, page: () => GptsToolsScreen()),

    // === ADD THIS NEW ROUTE ===
    GetPage(
      name: _Paths.ModelSelectionPage,
      page: () => const ModelSelectionPage(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: _Paths.SubscriptionPage,
      page: () => const SubscriptionPage(),
      transition: Transition.rightToLeft,
    ),
  ];
}
