# Supabase Setup Guide for SU Guide

## 📋 Overview
This guide will help you set up Supabase for the SU Guide project with complete authentication and database configuration.

## 🚀 Quick Start

### 1. Install Dependencies
Run the following command to install Supabase Flutter package:
```bash
flutter pub get
```

### 2. Create Database Tables
1. Go to your Supabase Dashboard: https://xdpnndzwdwwzhfwihldc.supabase.co
2. Navigate to **SQL Editor**
3. Copy and paste the contents of `supabase_tables.sql`
4. Click **Run** to execute the SQL script

This will create:
- ✅ Profiles table
- ✅ Places table
- ✅ Properties table (للسكن)
- ✅ Services table
- ✅ Events table
- ✅ Favorites table
- ✅ Reviews table
- ✅ Connections table (للأصدقاء)
- ✅ All necessary triggers and policies

### 3. Configure Authentication

#### Enable Email Authentication:
1. Go to **Authentication** → **Providers**
2. Enable **Email** provider
3. Configure email templates if needed

#### Enable Phone Authentication (Optional):
1. Go to **Authentication** → **Providers**
2. Enable **Phone** provider
3. Configure SMS provider (Twilio, MessageBird, etc.)

## 📁 Project Structure

```
lib/
├── core/
│   └── config/
│       └── supabase_config.dart          # Supabase configuration
├── features/
    └── auth/
        ├── data/
        │   └── services/
        │       └── auth_service.dart      # Auth service methods
        └── presentation/
            ├── controllers/
            │   └── auth_controller.dart   # Auth state management
            └── bindings/
                └── auth_bindings.dart     # GetX bindings
```

## 🔐 Authentication Methods

### 1. Sign Up with Email
```dart
final authController = Get.find<AuthController>();

final success = await authController.signUp(
  email: 'user@example.com',
  password: 'password123',
  firstName: 'John',
  lastName: 'Doe',
  phone: '+1234567890',
);

if (success) {
  // Navigate to home screen
} else {
  // Show error: authController.errorMessage
}
```

### 2. Sign In with Email
```dart
final success = await authController.signIn(
  email: 'user@example.com',
  password: 'password123',
);
```

### 3. Sign In with Phone OTP
```dart
// Step 1: Send OTP
final sent = await authController.signInWithPhone(
  phone: '+1234567890',
);

// Step 2: Verify OTP
final verified = await authController.verifyPhoneOTP(
  phone: '+1234567890',
  otp: '123456',
);
```

### 4. Reset Password
```dart
final success = await authController.resetPassword(
  email: 'user@example.com',
);
```

### 5. Update Password
```dart
final success = await authController.updatePassword(
  newPassword: 'newPassword123',
);
```

### 6. Sign Out
```dart
await authController.signOut();
```

## 👤 User Profile Management

### Get User Profile
```dart
final profile = await authController.getUserProfile();
if (profile != null) {
  print('Name: ${profile['first_name']} ${profile['last_name']}');
  print('Email: ${profile['email']}');
}
```

### Update User Profile
```dart
final success = await authController.updateUserProfile(
  data: {
    'first_name': 'Jane',
    'last_name': 'Smith',
    'bio': 'Hello world!',
    'location': {
      'city': 'San Jose',
      'country': 'USA',
    },
    'interests': ['Sports', 'Music'],
  },
);
```

## 🔄 Auth State Listening

The `AuthController` automatically listens to auth state changes. You can use it in your UI:

```dart
Obx(() {
  if (authController.isAuthenticated) {
    return HomeScreen();
  } else {
    return LoginScreen();
  }
})
```

## 📊 Database Queries

### Direct Supabase Queries
```dart
import 'package:nudge/core/config/supabase_config.dart';

// Get all properties
final properties = await SupabaseConfig.client
    .from('properties')
    .select()
    .eq('is_available', true);

// Get user's favorites
final favorites = await SupabaseConfig.client
    .from('favorites')
    .select()
    .eq('user_id', userId);

// Add to favorites
await SupabaseConfig.client
    .from('favorites')
    .insert({
      'user_id': userId,
      'item_id': propertyId,
      'item_type': 'property',
    });
```

## 🔒 Row Level Security (RLS)

All tables have RLS enabled with appropriate policies:

- **Profiles**: Public read, users can update their own
- **Places/Properties/Services/Events**: Public read for active items
- **Favorites**: Users can only see/manage their own
- **Reviews**: Public read, users can manage their own
- **Connections**: Users can see their own connections

## 🌐 API Response Format

### Success Response
```json
{
  "status": "success",
  "message": "Operation successful",
  "data": {
    "user": {...},
    "token": {...}
  }
}
```

### Error Response
```json
{
  "status": "error",
  "message": "Error description",
  "error_code": "AUTH_001"
}
```

## 🛠️ Troubleshooting

### Issue: "Invalid API key"
- Check that the Supabase URL and Anon Key are correct in `supabase_config.dart`

### Issue: "Row Level Security policy violation"
- Ensure RLS policies are properly set up using the SQL script
- Check that the user is authenticated for protected operations

### Issue: "Email already exists"
- This is expected behavior - use sign in instead of sign up

## 📝 Environment Variables (Optional)

For better security, you can use environment variables:

1. Create `.env` file:
```
SUPABASE_URL=https://xdpnndzwdwwzhfwihldc.supabase.co
SUPABASE_ANON_KEY=your_anon_key_here
```

2. Add `flutter_dotenv` to `pubspec.yaml`
3. Update `supabase_config.dart` to read from env

## 🔗 Useful Links

- [Supabase Dashboard](https://xdpnndzwdwwzhfwihldc.supabase.co)
- [Supabase Flutter Docs](https://supabase.com/docs/reference/dart/introduction)
- [Supabase Auth Docs](https://supabase.com/docs/guides/auth)

## 📞 Support

For issues or questions, contact the development team.
