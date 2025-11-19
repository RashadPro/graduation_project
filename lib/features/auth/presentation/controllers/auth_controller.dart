import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nudge/features/auth/data/services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isAuthenticated = false.obs;
  final RxString _errorMessage = ''.obs;

  User? get currentUser => _currentUser.value;
  bool get isLoading => _isLoading.value;
  bool get isAuthenticated => _isAuthenticated.value;
  String get errorMessage => _errorMessage.value;

  @override
  void onInit() {
    super.onInit();
    _initAuthListener();
    _checkAuthStatus();
  }

  void _initAuthListener() {
    _authService.authStateChanges.listen((AuthState state) {
      _currentUser.value = state.session?.user;
      _isAuthenticated.value = state.session != null;
      print('Auth State Changed: ${state.session != null}'); // للتصحيح
      print('User: ${state.session?.user?.email}'); // للتصحيح
    });
  }

  void _checkAuthStatus() {
    _currentUser.value = _authService.currentUser;
    _isAuthenticated.value = _authService.isAuthenticated;
    print('Initial Auth Check: ${_isAuthenticated.value}'); // للتصحيح
    print('Current User: ${_currentUser.value?.email}'); // للتصحيح
  }

  // Sign up with email and password
  Future<bool> signUp({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? phone,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      // Validate email format
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(email)) {
        _errorMessage.value = 'Invalid email format';
        return false;
      }

      final metadata = <String, dynamic>{};
      if (firstName != null) metadata['first_name'] = firstName;
      if (lastName != null) metadata['last_name'] = lastName;
      if (phone != null) metadata['phone'] = phone;

      final response = await _authService.signUp(
        email: email.trim().toLowerCase(),
        password: password,
        metadata: metadata.isNotEmpty ? metadata : null,
      );

      if (response.user != null) {
        // Create user profile in database
        await _authService.createUserProfile(
          userId: response.user!.id,
          data: {
            'email': email.trim().toLowerCase(),
            'first_name': firstName,
            'last_name': lastName,
            'phone': phone,
            'created_at': DateTime.now().toIso8601String(),
          },
        );

        _currentUser.value = response.user;
        _isAuthenticated.value = true;
        return true;
      }

      return false;
    } on AuthException catch (e) {
      // Better error messages
      if (e.message.contains('already registered')) {
        _errorMessage.value = 'This email is already registered';
      } else if (e.message.contains('invalid')) {
        _errorMessage.value = 'Invalid email or password format';
      } else {
        _errorMessage.value = e.message;
      }
      print('Auth Error: ${e.message}'); // للتصحيح
      return false;
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred: $e';
      print('Unexpected Error: $e'); // للتصحيح
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Sign in with email and password
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final response = await _authService.signIn(
        email: email,
        password: password,
      );

      if (response.user != null) {
        _currentUser.value = response.user;
        _isAuthenticated.value = true;
        return true;
      }

      return false;
    } on AuthException catch (e) {
      _errorMessage.value = e.message;
      return false;
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Sign in with phone OTP
  Future<bool> signInWithPhone({
    required String phone,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      await _authService.signInWithPhone(phone: phone);
      return true;
    } on AuthException catch (e) {
      _errorMessage.value = e.message;
      return false;
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Verify phone OTP
  Future<bool> verifyPhoneOTP({
    required String phone,
    required String otp,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      final response = await _authService.verifyPhoneOTP(
        phone: phone,
        token: otp,
      );

      if (response.user != null) {
        _currentUser.value = response.user;
        _isAuthenticated.value = true;
        return true;
      }

      return false;
    } on AuthException catch (e) {
      _errorMessage.value = e.message;
      return false;
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      _isLoading.value = true;
      await _authService.signOut();
      _currentUser.value = null;
      _isAuthenticated.value = false;
    } catch (e) {
      _errorMessage.value = 'Failed to sign out';
    } finally {
      _isLoading.value = false;
    }
  }

  // Reset password
  Future<bool> resetPassword({
    required String email,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      await _authService.resetPassword(email: email);
      return true;
    } on AuthException catch (e) {
      _errorMessage.value = e.message;
      return false;
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Update password
  Future<bool> updatePassword({
    required String newPassword,
  }) async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      await _authService.updatePassword(newPassword: newPassword);
      return true;
    } on AuthException catch (e) {
      _errorMessage.value = e.message;
      return false;
    } catch (e) {
      _errorMessage.value = 'An unexpected error occurred';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Get user profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      if (_currentUser.value == null) return null;

      final profile = await _authService.getUserProfile(
        _currentUser.value!.id,
      );
      return profile;
    } catch (e) {
      _errorMessage.value = 'Failed to load profile';
      return null;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile({
    required Map<String, dynamic> data,
  }) async {
    try {
      if (_currentUser.value == null) return false;

      _isLoading.value = true;
      await _authService.updateUserProfile(
        userId: _currentUser.value!.id,
        data: data,
      );
      return true;
    } catch (e) {
      _errorMessage.value = 'Failed to update profile';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  void clearError() {
    _errorMessage.value = '';
  }

  // Force clear all auth data (for debugging)
  Future<void> forceSignOut() async {
    try {
      _isLoading.value = true;
      
      // Sign out from Supabase
      await _authService.signOut();
      
      // Clear local state
      _currentUser.value = null;
      _isAuthenticated.value = false;
      _errorMessage.value = '';
      
      print('🔄 Force sign out completed'); // للتصحيح
    } catch (e) {
      print('❌ Error in force sign out: $e'); // للتصحيح
      // Force clear local state even if sign out fails
      _currentUser.value = null;
      _isAuthenticated.value = false;
    } finally {
      _isLoading.value = false;
    }
  }

  // Ensure valid session before making API calls
  Future<bool> ensureValidSession() async {
    try {
      final isValid = await _authService.ensureValidSession();
      if (!isValid) {
        // Session is invalid, sign out user
        print('❌ Session invalid, signing out user');
        await forceSignOut();
        return false;
      }
      return true;
    } catch (e) {
      print('❌ Error ensuring valid session: $e');
      await forceSignOut();
      return false;
    }
  }
}
