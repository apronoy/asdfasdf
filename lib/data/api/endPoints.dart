class ApiEndpoints {
  static const String baseUrl =
      "https://sung-unapposite-overoptimistically.ngrok-free.dev/api/v1/";
  /*  static const String baseUrl =
      "http://10.10.13.75:8082/api/v1/";*/
  static const String login = "accounts/login/";
  static const String signup = "accounts/register/";
  static const String resetPassword = "accounts/reset-password/";
  static const String accountActivation = "accounts/activate/";
  static const String logout = "accounts/logout/";
  static const String forgotPassword = "accounts/forgot-password/";
  static const String transactionHistory = "accounts/transactions/";
  static const String imageModels = "list/?model_type=text_to_image";
  static const String videoModels = "list/?model_type=text_to_video";
  static const String videoEffectModels = "list/?model_type=video_effect";
  static const String chatSession = "chat/session/list/";
  // Use WSS (Secure WebSocket) instead of WS for real devices
  static const String wsBaseUrl =
      "ws://sung-unapposite-overoptimistically.ngrok-free.dev/ws/chat/";
  /* static const String wsBaseUrl =
      "ws://10.10.13.75:8082/ws/chat/";*/
  static const String refreshToken = "accounts/token/refresh/";
  static const String profile = "accounts/profile/";
  static const String invoiceList = "invoices/list/";
  static const String planList = "plan/list/";
  static const String socialLogin = "accounts/social-login/";
  static const String googleLogin = "accounts/google/login/";
  static const String creditAccount = "accounts/credit-account/";
}
