import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nudge/core/config/supabase_config.dart';

class AuthService {
  final SupabaseClient _supabase = SupabaseConfig.client;

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Get current session
  Session? get currentSession => _supabase.auth.currentSession;

  // Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  // Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: metadata,
        emailRedirectTo: null, // Disable email confirmation redirect

      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Sign in with phone OTP
  Future<void> signInWithPhone({
    required String phone,
  }) async {
    try {
      await _supabase.auth.signInWithOtp(
        phone: phone,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Verify phone OTP
  Future<AuthResponse> verifyPhoneOTP({
    required String phone,
    required String token,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.sms,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword({
    required String email,
  }) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      rethrow;
    }
  }

  // Update password
  Future<UserResponse> updatePassword({
    required String newPassword,
  }) async {
    try {
      final response = await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Update user metadata
  Future<UserResponse> updateUserMetadata({
    required Map<String, dynamic> metadata,
  }) async {
    try {
      final response = await _supabase.auth.updateUser(
        UserAttributes(data: metadata),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Get user profile from database
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Update user profile in database
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _supabase.from('profiles').update(data).eq('id', userId);
    } catch (e) {
      rethrow;
    }
  }

  // Create user profile in database
  Future<void> createUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    try {
      // Use upsert instead of insert to handle duplicate keys
      await _supabase.from('profiles').upsert({
        'id': userId,
        ...data,
      });
    } catch (e) {
      print('Error creating profile: $e');
      rethrow;
    }
  }

  // Listen to auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Refresh session
  Future<AuthResponse> refreshSession() async {
    try {
      final response = await _supabase.auth.refreshSession();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Check if token is expired and refresh if needed
  Future<bool> ensureValidSession() async {
    try {
      final session = currentSession;
      if (session == null) {
        print('❌ No session found');
        return false;
      }

      // Check if token is expired (with 5 minute buffer)
      final expiresAt = DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000);
      final now = DateTime.now();
      final buffer = Duration(minutes: 5);
      
      if (expiresAt.isBefore(now.add(buffer))) {
        print('🔄 Token expired or expiring soon, refreshing...');
        try {
          final response = await refreshSession();
          if (response.session != null) {
            print('✅ Session refreshed successfully');
            return true;
          } else {
            print('❌ Failed to refresh session');
            return false;
          }
        } catch (e) {
          print('❌ Error refreshing session: $e');
          return false;
        }
      }

      print('✅ Session is valid');
      return true;
    } catch (e) {
      print('❌ Error checking session: $e');
      return false;
    }
  }
}
