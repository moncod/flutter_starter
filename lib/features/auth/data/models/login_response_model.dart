import 'user_model.dart';

class LoginResponseModel {
  const LoginResponseModel({required this.user, required this.token});

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        user: UserModel.fromJson(
          Map<String, dynamic>.from(json['user'] as Map),
        ),
        token: json['token'] as String? ?? '',
      );

  final UserModel user;
  final String token;
}
