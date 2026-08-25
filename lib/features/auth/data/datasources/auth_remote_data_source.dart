import 'package:dio/dio.dart';

import '../../../../core/errors/app_error.dart';
import '../../../../core/network/api_client.dart';
import '../models/api_response.dart';
import '../models/login_request_model.dart';
import '../models/login_response_model.dart';
import '../models/reset_password_request_model.dart';
import '../models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<LoginResponseModel> login(LoginRequestModel request);
  Future<String> forgotPassword(String email);
  Future<String> resetPassword(ResetPasswordRequestModel request);
  Future<LoginResponseModel> socialLogin(
    String provider,
    Map<String, dynamic> credential,
  );
  Future<UserModel> currentUser();
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: request.toJson(),
    );
    final body = Map<String, dynamic>.from(response.data!);
    final apiResponse = ApiResponse<LoginResponseModel>.fromJson(
      body,
      (data) =>
          LoginResponseModel.fromJson(Map<String, dynamic>.from(data as Map)),
    );
    if (!apiResponse.success || apiResponse.data == null) {
      throw AppError(
        AppErrorType.api,
        apiResponse.message,
        fieldErrors: apiResponse.errors,
      );
    }
    return apiResponse.data!;
  }

  @override
  Future<String> forgotPassword(String email) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/auth/forgot-password',
        data: {'email': email},
      );
      final apiResponse = ApiResponse<Object?>.fromJson(
        Map<String, dynamic>.from(response.data!),
        (data) => data,
      );
      if (!apiResponse.success) {
        throw AppError(
          AppErrorType.api,
          apiResponse.message,
          fieldErrors: apiResponse.errors,
        );
      }
      return apiResponse.message;
    } on DioException catch (error) {
      _throwMappedError(error);
    }
  }

  @override
  Future<String> resetPassword(ResetPasswordRequestModel request) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/auth/reset-password',
        data: request.toJson(),
      );
      final apiResponse = ApiResponse<Object?>.fromJson(
        Map<String, dynamic>.from(response.data!),
        (data) => data,
      );
      if (!apiResponse.success) {
        throw AppError(
          AppErrorType.api,
          apiResponse.message,
          fieldErrors: apiResponse.errors,
        );
      }
      return apiResponse.message;
    } on DioException catch (error) {
      _throwMappedError(error);
    }
  }

  Never _throwMappedError(DioException error) {
    final mapped = error.error;
    if (mapped is AppError) throw mapped;
    throw error;
  }

  @override
  Future<LoginResponseModel> socialLogin(
    String provider,
    Map<String, dynamic> credential,
  ) async {
    final response = await _apiClient.dio.post<Map<String, dynamic>>(
      '/auth/$provider',
      data: credential,
    );
    final apiResponse = ApiResponse<LoginResponseModel>.fromJson(
      Map<String, dynamic>.from(response.data!),
      (data) =>
          LoginResponseModel.fromJson(Map<String, dynamic>.from(data as Map)),
    );
    if (!apiResponse.success || apiResponse.data == null) {
      throw AppError(
        AppErrorType.api,
        apiResponse.message,
        fieldErrors: apiResponse.errors,
      );
    }
    return apiResponse.data!;
  }

  @override
  Future<UserModel> currentUser() async {
    final response = await _apiClient.dio.get<Map<String, dynamic>>('/auth/me');
    final body = Map<String, dynamic>.from(response.data!);
    final apiResponse = ApiResponse<UserModel>.fromJson(
      body,
      (data) => UserModel.fromJson(Map<String, dynamic>.from(data as Map)),
    );
    if (!apiResponse.success || apiResponse.data == null) {
      throw AppError(
        AppErrorType.api,
        apiResponse.message,
        fieldErrors: apiResponse.errors,
      );
    }
    return apiResponse.data!;
  }

  @override
  Future<void> logout() => _apiClient.dio.post<void>('/auth/logout');
}
