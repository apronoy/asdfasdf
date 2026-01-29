class LoginResponse {
  final String accessToken;
  final String refreshToken;
  final User user;

  LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['access'].toString(),
      refreshToken: json['refresh'].toString(),
      user: User.fromJson(json['user']),
    );
  }
}

class User {
  final int userId;
  final String email;
  final String username;
  final String? firstName;
  final String? lastName;
  final bool isActive;
  final bool isSubscribed;
  final double creditsBalance;

  User({
    required this.userId,
    required this.email,
    required this.username,
    this.firstName,
    this.lastName,
    required this.isActive,
    required this.isSubscribed,
    required this.creditsBalance,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    String? fName = json['first_name']?.toString();
    String? lName = json['last_name']?.toString();
    return User(
      userId:
          int.tryParse((json['user_id'] ?? json['user'])?.toString() ?? '0') ??
          0,
      email: json['email']?.toString() ?? '',
      username:
          (json['username'] == null || json['username'].toString() == "null")
          ? 'User'
          : json['username'].toString(),
      firstName: (fName == "null") ? null : fName,
      lastName: (lName == "null") ? null : lName,
      isActive: json['is_active'] ?? false,
      isSubscribed:
          json['subscribed'] ??
          json['is_subscribed'] ??
          json['subscription'] ??
          false,
      creditsBalance:
          double.tryParse(json['credits_balance']?.toString() ?? '0.0') ?? 0.0,
    );
  }
}
