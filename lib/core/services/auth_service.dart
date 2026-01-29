import '../../data/api/api_client.dart';
import '../../data/api/api_response.dart' show ApiResponse;
import '../../data/api/endPoints.dart';
import '../../data/models/login_response.dart';
import '../../data/models/signup_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/image_model.dart';
import '../../data/models/invoice_model.dart';
import '../../data/models/plan_model.dart';
import 'package:dio/dio.dart';
import '../../data/api/api_exception.dart';
import 'storage_service.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  Future<ApiResponse<LoginResponse>> login(
    String email,
    String password,
  ) async {
    try {
      final response = await _apiClient.post(ApiEndpoints.login, {
        "email": email,
        "password": password,
      });

      final data = response.data;

      if (data is! Map<String, dynamic>) {
        throw Exception("Invalid response format");
      }

      final loginData = LoginResponse.fromJson(data);
      return ApiResponse.success(loginData);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<LoginResponse>> socialLogin({
    required String email,
    required String firstName,
    required String lastName,
    required String provider,
    required String providerId,
  }) async {
    try {
      final response = await _apiClient.post(ApiEndpoints.socialLogin, {
        "email": email,
        "first_name": firstName,
        "last_name": lastName,
        "provider": provider,
        "provider_id": providerId,
      });

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw Exception("Invalid response format");
      }

      final loginData = LoginResponse.fromJson(data);
      return ApiResponse.success(loginData);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<SignupResponse>> register({
    required String name,
    required String email,
    required String password,
    required String conpassword,
  }) async {
    try {
      final response = await _apiClient.post(ApiEndpoints.signup, {
        "username": name,
        "email": email,
        "password": password,
        "confirm_password": conpassword,
      });

      final data = response.data;
      print("DEBUG: API Response Data: $data");

      if (data is! Map<String, dynamic>) {
        throw Exception("Invalid response format");
      }

      final signupData = SignupResponse.fromJson(data);
      return ApiResponse.success(signupData);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> resetPassword({
    required String email,
    required String password,
    required String code,
  }) async {
    try {
      final response = await _apiClient.post(ApiEndpoints.resetPassword, {
        "email": email,
        "password": password,
        "code": code,
      });

      return ApiResponse.success(response.data);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> accountActivation({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _apiClient.post(ApiEndpoints.accountActivation, {
        "email": email,
        "code": int.tryParse(code) ?? code,
      });

      return ApiResponse.success(response.data);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> logout() async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();
      final refreshToken = await storage.getRefreshToken();

      if (accessToken == null || refreshToken == null) {
        // Optionally handle if tokens are missing (e.g., just clear and return success)
        await storage.clearAll();
        return ApiResponse.success({"message": "Logged out locally"});
      }

      final response = await _apiClient.post(
        ApiEndpoints.logout,
        {"refresh": refreshToken},
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      await storage.clearAll();

      return ApiResponse.success(response.data);
    } catch (e) {
      // Even if API fails, clear tokens locally
      await StorageService().clearAll();
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> forgotPassword({
    required String email,
  }) async {
    try {
      final response = await _apiClient.post(ApiEndpoints.forgotPassword, {
        "email": email,
      });

      return ApiResponse.success(response.data);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  /// Delete the current user's account. Calls DELETE on the profile endpoint.
  Future<ApiResponse<Map<String, dynamic>>> deleteAccount() async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.delete(
        ApiEndpoints.profile,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      // Clear local data regardless of server result
      await storage.clearAll();

      return ApiResponse.success(response.data);
    } catch (e) {
      // Ensure local data cleared on error as a fallback
      await StorageService().clearAll();
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<TransactionModel>> getTransactionHistory() async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.get(
        ApiEndpoints.transactionHistory,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      dynamic data = response.data;
      if (data is List) {
        // If API returns a List directly, wrap it in a map to match TransactionModel expectation
        data = <String, dynamic>{
          "count": data.length,
          "next": null,
          "previous": null,
          "results": data,
        };
      }

      final model = TransactionModel.fromJson(data);
      return ApiResponse.success(model);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  // Static cache to persist data across service instances
  static List<ImageModel>? _cachedImageModels;
  static List<ImageModel>? _cachedVideoModels;
  static List<ImageModel>? _cachedVideoEffectModels;
  static final Map<String, List<ImageModel>> _cachedModelsByType = {};

  Future<ApiResponse<List<ImageModel>>> getImageModels() async {
    if (_cachedImageModels != null) {
      return ApiResponse.success(_cachedImageModels!);
    }
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.get(
        ApiEndpoints.imageModels,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      final List<dynamic> data = response.data is List ? response.data : [];
      final models = data.map((json) => ImageModel.fromJson(json)).toList();
      _cachedImageModels = models; // Cache the result

      return ApiResponse.success(models);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<List<ImageModel>>> getVideoModels() async {
    if (_cachedVideoModels != null) {
      return ApiResponse.success(_cachedVideoModels!);
    }
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.get(
        ApiEndpoints.videoModels,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      final List<dynamic> data = response.data is List ? response.data : [];
      final models = data.map((json) => ImageModel.fromJson(json)).toList();
      _cachedVideoModels = models; // Cache the result

      return ApiResponse.success(models);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<List<ImageModel>>> getVideoEffectModels() async {
    if (_cachedVideoEffectModels != null) {
      return ApiResponse.success(_cachedVideoEffectModels!);
    }
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.get(
        ApiEndpoints.videoEffectModels,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      final List<dynamic> data = response.data is List ? response.data : [];
      final models = data.map((json) => ImageModel.fromJson(json)).toList();
      _cachedVideoEffectModels = models; // Cache the result

      return ApiResponse.success(models);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<List<ImageModel>>> getModelsByType(
    String type, {
    bool forceRefresh = false,
  }) async {
    // Clear cache if force refresh is requested
    if (forceRefresh && _cachedModelsByType.containsKey(type)) {
      _cachedModelsByType.remove(type);
    }

    if (_cachedModelsByType.containsKey(type)) {
      return ApiResponse.success(_cachedModelsByType[type]!);
    }
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.get(
        "list/?model_type=$type",
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      final List<dynamic> data = response.data is List ? response.data : [];
      final models = data.map((json) => ImageModel.fromJson(json)).toList();
      _cachedModelsByType[type] = models; // Cache the result

      return ApiResponse.success(models);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> createChatSession({
    required int modelId,
    required String sessionType,
    String? imagePath,
  }) async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) return ApiResponse.error("Not authenticated");

      dynamic data;
      if (imagePath != null) {
        data = FormData.fromMap({
          "model": modelId,
          "session_type": sessionType,
          "image": await MultipartFile.fromFile(
            imagePath,
            filename: imagePath.split('/').last,
          ),
        });
      } else {
        data = {"model": modelId, "session_type": sessionType};
      }

      final response = await _apiClient.post(
        ApiEndpoints.chatSession,
        data,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResponse.success(response.data);
      } else {
        return ApiResponse.error("Failed to create chat session");
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> sendChatMessage({
    required int sessionId,
    required String message,
  }) async {
    // This is now handled via WebSocket in ModelChatView
    return ApiResponse.error("Use WebSocket for messaging");
  }

  Future<ApiResponse<Map<String, dynamic>>> createVideoEffectSession({
    required int modelId,
    required String imageBase64,
    required String sessionType,
    String? negativePrompt,
    Map<String, dynamic> extraParams = const {},
  }) async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) return ApiResponse.error("Not authenticated");

      final Map<String, dynamic> data = {
        "model": modelId,
        "session_type": sessionType,
        "images": [imageBase64],
        "negative_prompt": negativePrompt,
        ...extraParams,
      };

      final response = await _apiClient.post(
        ApiEndpoints.chatSession,
        data,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResponse.success(response.data);
      } else {
        return ApiResponse.error("Failed to create video effect session");
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<List<Map<String, dynamic>>>> getChatSessions() async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) return ApiResponse.error("Not authenticated");

      final response = await _apiClient.get(
        ApiEndpoints.chatSession,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        List<dynamic> results = [];
        if (data is List) {
          results = data;
        } else if (data is Map && data.containsKey('results')) {
          results = data['results'] ?? [];
        }
        return ApiResponse.success(results.cast<Map<String, dynamic>>());
      } else {
        return ApiResponse.error("Failed to fetch chat sessions");
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> getChatSession(
    int sessionId,
  ) async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) return ApiResponse.error("Not authenticated");

      final response = await _apiClient.get(
        "${ApiEndpoints.chatSession}$sessionId/",
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      if (response.statusCode == 200) {
        return ApiResponse.success(response.data);
      } else {
        return ApiResponse.error("Failed to fetch session details");
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<void>> deleteChatSession(int sessionId) async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) return ApiResponse.error("Not authenticated");

      final response = await _apiClient.delete(
        "${ApiEndpoints.chatSession}$sessionId/",
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      if (response.statusCode == 204) {
        return ApiResponse.success(null);
      } else {
        return ApiResponse.error("Failed to delete session");
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> updateChatSession(
    int sessionId,
    Map<String, dynamic> data,
  ) async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) return ApiResponse.error("Not authenticated");

      final response = await _apiClient.patch(
        "${ApiEndpoints.chatSession}$sessionId/",
        data,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      if (response.statusCode == 200) {
        return ApiResponse.success(response.data);
      } else {
        return ApiResponse.error("Failed to update session");
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  /// Validates if the user has a valid access token
  /// Returns true if authenticated, false otherwise
  Future<bool> isAuthenticated() async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) return false;

      // Try to make a simple authenticated request to verify token validity
      final response = await _apiClient.get(
        ApiEndpoints.transactionHistory,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      return response.statusCode == 200;
    } catch (e) {
      if (e is NetworkException || e is ServerException) {
        // If network or server error, assume user is still logged in to avoid auto-logout
        return true;
      }
      // If token is invalid (401), ApiClient would have tried to refresh.
      // If it still throws 401, it means refresh failed.
      // We can try one last explicit refresh or just accept it.
      if (e is UnauthorizedException) {
        return await _tryRefreshToken();
      }
      // For other errors, err on the side of staying logged in
      return true;
    }
  }

  /// Fast check to see if a session exists without network calls
  Future<bool> hasToken() async {
    final storage = StorageService();
    final token = await storage.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Attempts to refresh the access token using the refresh token
  Future<bool> _tryRefreshToken() async {
    try {
      final StorageService storage = StorageService();
      final refreshToken = await storage.getRefreshToken();

      if (refreshToken == null) return false;

      final response = await _apiClient.post(ApiEndpoints.refreshToken, {
        "refresh": refreshToken,
      });

      if (response.statusCode == 200 && response.data != null) {
        final newAccessToken = response.data['access'];
        final newRefreshToken = response.data['refresh'] ?? refreshToken;

        if (newAccessToken != null) {
          await storage.saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
          );
          return true;
        }
      }
      return false;
    } catch (e) {
      // PROPER LOGOUT CHECK: Only clear tokens if specific auth errors occur
      if (e is BadRequestException || e is UnauthorizedException) {
        await StorageService().clearTokens();
        return false;
      }
      // If NetworkException or other, DO NOT clear tokens. return false for this attempt, but keep session.
      if (e is NetworkException) {
        return false;
      }

      // precise handling for DioException if leaked
      if (e is DioException) {
        if (e.type == DioExceptionType.badResponse) {
          await StorageService().clearTokens();
          return false;
        }
        return false; // keep tokens for timeout/other
      }

      // specific safety: if we don't know the error, maybe don't clear tokens blindly
      return false;
    }
  }

  /// Get current user profile (useful for checking auth status)
  Future<ApiResponse<Map<String, dynamic>>> getCurrentUser() async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.get(
        ApiEndpoints.profile,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      return ApiResponse.success(response.data);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<List<InvoiceModel>>> getInvoices() async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.get(
        ApiEndpoints.invoiceList,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      final data = response.data;
      if (data is List) {
        final invoices = data
            .map((json) => InvoiceModel.fromJson(json))
            .toList();
        return ApiResponse.success(invoices);
      } else if (data is Map<String, dynamic> && data.containsKey('results')) {
        final List<dynamic> results = data['results'];
        final invoices = results
            .map((json) => InvoiceModel.fromJson(json))
            .toList();
        return ApiResponse.success(invoices);
      } else {
        return ApiResponse.error("Invalid response format");
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<InvoiceModel>> getInvoiceDetail(int id) async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.get(
        "${ApiEndpoints.invoiceList}$id/",
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return ApiResponse.success(InvoiceModel.fromJson(data));
      } else {
        return ApiResponse.error("Invalid response format");
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> updateProfile({
    required int userId,
    String? firstName,
    String? lastName,
    String? avatarPath,
  }) async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) return ApiResponse.error("Not authenticated");

      // Helper to create a fresh FormData object for each request attempt
      // This is crucial because Dio FormData can only be sent once.
      Future<FormData> createFormData() async {
        Map<String, dynamic> data = {"user": userId};
        if (firstName != null) data['first_name'] = firstName;
        if (lastName != null) data['last_name'] = lastName;

        if (avatarPath != null) {
          data['avatar'] = await MultipartFile.fromFile(
            avatarPath,
            filename: avatarPath.split('/').last,
          );
        }
        return FormData.fromMap(data);
      }

      try {
        // Attempt 1: PATCH
        final response = await _apiClient.patch(
          "${ApiEndpoints.profile}$userId/",
          await createFormData(),
          options: Options(headers: {"Authorization": "Bearer $accessToken"}),
        );
        return ApiResponse.success(response.data);
      } catch (e) {
        // Check for specific profile-not-found indicators
        final errorStr = e.toString().toLowerCase();
        final isNotFound =
            (e is ApiException && e.statusCode == 404) ||
            errorStr.contains("no userprofile matches") ||
            errorStr.contains("not found");

        if (isNotFound) {
          // Mandatory check for POST (Create)
          if ((firstName?.isEmpty ?? true) || (lastName?.isEmpty ?? true)) {
            return ApiResponse.error(
              "First name and Last name are mandatory to create your profile",
            );
          }

          // Attempt 2: POST (Create NEW Profile)
          final postResponse = await _apiClient.post(
            ApiEndpoints.profile,
            await createFormData(),
            options: Options(headers: {"Authorization": "Bearer $accessToken"}),
          );
          return ApiResponse.success(postResponse.data);
        }
        rethrow;
      }
    } catch (e) {
      String msg = e.toString();
      if (e is ApiException) {
        msg = e.message;
      }
      return ApiResponse.error(msg);
    }
  }

  Future<ApiResponse<List<PlanModel>>> getPlans() async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) {
        return ApiResponse.error("Not authenticated");
      }

      final response = await _apiClient.get(
        ApiEndpoints.planList,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      final data = response.data;
      if (data is List) {
        final plans = data.map((json) => PlanModel.fromJson(json)).toList();
        return ApiResponse.success(plans);
      } else if (data is Map<String, dynamic> && data.containsKey('results')) {
        final List<dynamic> results = data['results'];
        final plans = results.map((json) => PlanModel.fromJson(json)).toList();
        return ApiResponse.success(plans);
      } else {
        return ApiResponse.error("Invalid response format");
      }
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }

  Future<ApiResponse<dynamic>> getCreditAccount() async {
    try {
      final StorageService storage = StorageService();
      final accessToken = await storage.getAccessToken();

      if (accessToken == null) return ApiResponse.error("Not authenticated");

      final response = await _apiClient.get(
        ApiEndpoints.creditAccount,
        options: Options(headers: {"Authorization": "Bearer $accessToken"}),
      );

      return ApiResponse.success(response.data);
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }
}
