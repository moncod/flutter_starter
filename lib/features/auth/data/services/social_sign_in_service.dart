import 'dart:io';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/app_error.dart';

class SocialCredential {
  const SocialCredential({required this.idToken, this.nonce, this.name});

  final String idToken;
  final String? nonce;
  final String? name;
}

class SocialSignInCancelled implements Exception {}

class SocialSignInService {
  Future<void>? _googleInitialization;

  Future<SocialCredential> google() async {
    try {
      await (_googleInitialization ??= GoogleSignIn.instance.initialize(
        serverClientId: AppConfig.googleServerClientId.isEmpty
            ? null
            : AppConfig.googleServerClientId,
      ));
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw const AppError(
          AppErrorType.authentication,
          'Google did not return an identity token.',
        );
      }
      return SocialCredential(idToken: token);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled ||
          error.code == GoogleSignInExceptionCode.interrupted) {
        throw SocialSignInCancelled();
      }
      throw const AppError(
        AppErrorType.authentication,
        'Google Sign-In is unavailable. Please try again.',
      );
    }
  }

  Future<SocialCredential> apple() async {
    try {
      final nonce = generateNonce();
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: _sha256(nonce),
      );
      final token = credential.identityToken;
      if (token == null || token.isEmpty) {
        throw const AppError(
          AppErrorType.authentication,
          'Apple did not return an identity token.',
        );
      }
      final name = [
        credential.givenName,
        credential.familyName,
      ].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');
      return SocialCredential(
        idToken: token,
        nonce: nonce,
        name: name.isEmpty ? null : name,
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        throw SocialSignInCancelled();
      }
      throw const AppError(
        AppErrorType.authentication,
        'Sign in with Apple is unavailable. Please try again.',
      );
    } on SignInWithAppleNotSupportedException {
      throw const AppError(
        AppErrorType.authentication,
        'Sign in with Apple is not supported on this device.',
      );
    }
  }

  bool get supportsApple => Platform.isIOS || Platform.isMacOS;

  String _sha256(String value) {
    return sha256.convert(utf8.encode(value)).toString();
  }
}
