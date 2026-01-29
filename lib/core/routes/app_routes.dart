// lib/routes/app_routes.dart

part of 'app_pages.dart';

abstract class Routes {
  Routes._();

  static const LOGIN = _Paths.LOGIN;
  static const Tools = _Paths.Tools;
  static const ChooseCreationView = _Paths.ChooseCreationView;
  static const SIGNUP = _Paths.SIGNUP;
  static const OTP = _Paths.OTP;
  static const ACTIVATION = _Paths.ACTIVATION;
  static const SplashView = _Paths.SplashView;
  static const ChatView = _Paths.ChatView;
  static const HomeView = _Paths.HomeView;
  static const LanguagePage = _Paths.LanguagePage;
  static const OnboardingPage = _Paths.OnboardingPage;
  static const CurvedBottomNavWidget = _Paths.CurvedBottomNavWidget;

  // === NEW ROUTES FOR TEXT TO VIDEO FLOW ===
  static const ModelSelectionPage = _Paths.ModelSelectionPage;
  static const SubscriptionPage = _Paths.SubscriptionPage;
}

abstract class _Paths {
  _Paths._();

  static const LOGIN = '/login';
  static const Tools = '/ToolsView';
  static const ChatView = '/chat';
  static const ChooseCreationView = '/ChooseCreationView';
  static const CurvedBottomNavWidget = '/bottomnavbar';

  static const SplashView = '/';
  static const SIGNUP = '/signup';
  static const HomeView = '/home';
  static const OTP = '/otp';
  static const ACTIVATION = '/activation';
  static const LanguagePage = '/LanguagePage';
  static const OnboardingPage = '/OnboardingPage';

  // === NEW PATH ===
  static const ModelSelectionPage = '/ModelSelectionPage';
  static const SubscriptionPage = '/SubscriptionPage';
}
