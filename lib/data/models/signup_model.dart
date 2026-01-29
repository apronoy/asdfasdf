class SignupResponse {
  final String message;
  final int userId;

  SignupResponse({required this.message, required this.userId});

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      message: json['message'] ?? "Account created successfully",
      userId: json['user_id'] != null
          ? int.tryParse(json['user_id'].toString()) ?? 0
          : 0,
    );
  }
}
