import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart';

import '../../../../core/errors/app_error.dart';
import '../../../../core/notifications/device_token_manager.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/services/social_sign_in_service.dart';
import '../../domain/entities/auth_session.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required AuthRepository authRepository,
    DeviceTokenManager? deviceTokenManager,
    Duration forgotPasswordCooldown = const Duration(seconds: 60),
  }) : _authRepository = authRepository,
       _deviceTokenManager = deviceTokenManager,
       _forgotPasswordCooldown = forgotPasswordCooldown;

  final AuthRepository _authRepository;
  final DeviceTokenManager? _deviceTokenManager;
  final Duration _forgotPasswordCooldown;
  Timer? _forgotPasswordTimer;
  final Observable<bool> isAuthenticated = Observable(false);
  final Observable<bool> isLoading = Observable(false);
  final Observable<User?> currentUser = Observable(null);
  final Observable<String?> errorMessage = Observable(null);
  final Observable<String?> forgotPasswordSuccess = Observable(null);
  final Observable<String?> resetPasswordSuccess = Observable(null);
  final Observable<int> resendCooldownSeconds = Observable(0);
  final ObservableMap<String, String> validationErrors = ObservableMap();

  bool get canResend => resendCooldownSeconds.value == 0;

  Future<void> restoreSession() async {
    if (!await _authRepository.hasStoredToken()) return;
    final user = await _runRequest(
      _authRepository.fetchCurrentUser,
      signedInOnSuccess: true,
    );
    if (user != null) {
      runInAction(() => currentUser.value = user);
      await _registerDeviceToken();
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    if (isLoading.value) return false;
    final session = await _runRequest(
      () => _authRepository.login(email: email, password: password),
      signedInOnSuccess: true,
    );
    if (session == null) return false;
    runInAction(() => currentUser.value = session.user);
    await _registerDeviceToken();
    notifyListeners();
    return true;
  }

  Future<bool> forgotPassword({required String email}) async {
    if (isLoading.value || !canResend) return false;
    runInAction(() {
      isLoading.value = true;
      errorMessage.value = null;
      forgotPasswordSuccess.value = null;
      validationErrors.clear();
    });
    try {
      final message = await _authRepository.forgotPassword(email: email);
      runInAction(() => forgotPasswordSuccess.value = message);
      _startForgotPasswordCooldown(_forgotPasswordCooldown.inSeconds);
      return true;
    } catch (error, stackTrace) {
      _handleFailure(error, stackTrace);
      if (error is AppError &&
          error.type == AppErrorType.rateLimited &&
          error.retryAfterSeconds != null) {
        _startForgotPasswordCooldown(error.retryAfterSeconds!);
      }
      return false;
    } finally {
      runInAction(() => isLoading.value = false);
      notifyListeners();
    }
  }

  Future<bool> resetPassword({
    required String token,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    if (isLoading.value) return false;
    runInAction(() {
      isLoading.value = true;
      errorMessage.value = null;
      resetPasswordSuccess.value = null;
      validationErrors.clear();
    });
    try {
      final message = await _authRepository.resetPassword(
        token: token,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      runInAction(() => resetPasswordSuccess.value = message);
      return true;
    } catch (error, stackTrace) {
      _handleFailure(error, stackTrace);
      return false;
    } finally {
      runInAction(() => isLoading.value = false);
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle() =>
      _socialLogin(_authRepository.loginWithGoogle);

  Future<bool> loginWithApple() => _socialLogin(_authRepository.loginWithApple);

  Future<bool> _socialLogin(Future<AuthSession> Function() request) async {
    if (isLoading.value) return false;
    final session = await _runRequest(request, signedInOnSuccess: true);
    if (session == null) return false;
    runInAction(() => currentUser.value = session.user);
    await _registerDeviceToken();
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    if (isLoading.value) return;
    runInAction(() {
      isLoading.value = true;
      errorMessage.value = null;
    });
    try {
      await _deviceTokenManager?.unregisterCurrentToken();
      await _authRepository.logout();
    } catch (error, stackTrace) {
      debugPrint('Logout failed: $error\n$stackTrace');
    } finally {
      runInAction(() {
        _clearAuthenticationState();
        isLoading.value = false;
      });
      notifyListeners();
    }
  }

  Future<T?> _runRequest<T>(
    Future<T> Function() request, {
    required bool signedInOnSuccess,
  }) async {
    runInAction(() {
      isLoading.value = true;
      errorMessage.value = null;
      validationErrors.clear();
    });
    try {
      final result = await request();
      runInAction(() => isAuthenticated.value = signedInOnSuccess);
      return result;
    } catch (error, stackTrace) {
      if (error is SocialSignInCancelled) return null;
      _handleFailure(error, stackTrace);
      return null;
    } finally {
      runInAction(() => isLoading.value = false);
      notifyListeners();
    }
  }

  void _handleFailure(Object error, StackTrace stackTrace) {
    debugPrint('Authentication request failed: $error\n$stackTrace');
    final appError = error is AppError
        ? error
        : const AppError(AppErrorType.unknown, 'Something went wrong.');
    runInAction(() {
      errorMessage.value = appError.message;
      validationErrors
        ..clear()
        ..addAll(
          appError.fieldErrors.map(
            (field, messages) => MapEntry(field, messages.join('\n')),
          ),
        );
      if (appError.type == AppErrorType.authentication) {
        _clearAuthenticationState();
      }
    });
  }

  void _startForgotPasswordCooldown(int seconds) {
    _forgotPasswordTimer?.cancel();
    runInAction(() => resendCooldownSeconds.value = seconds > 0 ? seconds : 0);
    if (seconds <= 0) return;
    _forgotPasswordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCooldownSeconds.value <= 1) {
        timer.cancel();
        _forgotPasswordTimer = null;
        runInAction(() => resendCooldownSeconds.value = 0);
        return;
      }
      runInAction(() => resendCooldownSeconds.value--);
    });
  }

  @override
  void dispose() {
    _forgotPasswordTimer?.cancel();
    _forgotPasswordTimer = null;
    super.dispose();
  }

  void _clearAuthenticationState() {
    isAuthenticated.value = false;
    currentUser.value = null;
  }

  Future<void> _registerDeviceToken() async {
    try {
      await _deviceTokenManager?.registerCurrentToken();
    } catch (error) {
      debugPrint('Device token registration failed: $error');
    }
  }
}
