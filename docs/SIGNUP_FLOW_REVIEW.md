# 📝 مراجعة مراحل إنشاء الحساب

## 🎯 التدفق الكامل:

```
1. OnboardingScreen (إدخال البيانات الأساسية)
   ↓
2. CreatePasswordScreen (إنشاء كلمة المرور)
   ↓
3. SignUp إلى Supabase
   ↓
4. Update Profile
   ↓
5. Success → Home
```

---

## 📋 المرحلة 1: OnboardingScreen

### البيانات المطلوبة:
- ✅ **Full Name** (إلزامي)
- ✅ **Email** (إلزامي + validation)
- ✅ **Phone** (اختياري)
- ✅ **Date of Birth** (إلزامي)
- ✅ **Location** (إلزامي)

### Validation:
```dart
- Full Name: required
- Email: required + email format
- Phone: optional
- DOB: required (18+ years)
- Location: required
```

### الملف:
`lib/features/onboarding/presentation/screens/onboarding_screen.dart`

### الزر:
```dart
AppOutlinedButtonWithArrow(
  text: 'CONTINUE',
  onPressed: () {
    if (controller.isOnboardingValid.value) {
      controller.moveToNextPage(currentIndex);
    }
  },
)
```

---

## 📋 المرحلة 2: CreatePasswordScreen

### البيانات المطلوبة:
- ✅ **Password** (إلزامي)
- ✅ **Confirm Password** (إلزامي)

### Password Requirements:
```dart
✅ 8 أحرف على الأقل
✅ رقم واحد على الأقل
✅ حرف واحد على الأقل
✅ رمز خاص واحد على الأقل
```

### Validation:
```dart
hasMinLength.value = value.length >= 8;
containsNumber.value = value.contains(RegExp(r'\d'));
containsLetter.value = value.contains(RegExp(r'[A-Za-z]'));
containsSymbol.value = value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>\[\]\\/~`_\-+=]'));
```

### الملف:
`lib/features/onboarding/presentation/screens/create_password_screen.dart`

### الزر:
```dart
AppOutlinedButtonWithArrow(
  text: 'CONTINUE',
  onPressed: () async {
    if (controller.isPasswordValid.value) {
      await controller.signUp(); // ← هنا يتم إنشاء الحساب!
    }
  },
)
```

---

## 🔐 المرحلة 3: SignUp Method

### الموقع:
`lib/features/onboarding/presentation/controllers/onboarding_controller.dart`

### الخطوات:

#### 1. Validation:
```dart
✅ Password valid?
✅ Passwords match?
✅ Email format valid?
```

#### 2. Collect Data:
```dart
final email = emailController.text.trim().toLowerCase();
final password = newPassword.text.trim();
final firstName = nameController.text.trim().split(' ').first;
final lastName = nameController.text.trim().split(' ').last;
final phone = phoneController.text.trim(); // optional
```

#### 3. Sign Up to Supabase:
```dart
final success = await authController.signUp(
  email: email,
  password: password,
  firstName: firstName,
  lastName: lastName,
  phone: phone,
);
```

#### 4. Update Profile:
```dart
await authController.updateUserProfile(
  data: {
    'date_of_birth': dob.value,
    'location': {
      'address': locationController.text.trim(),
    },
    'interests': selectedInterests,
  },
);
```

#### 5. Success:
```dart
Get.snackbar('Success', 'Account created successfully!');
await Future.delayed(Duration(seconds: 1));
Get.offAllNamed(AppRoutes.bottomNav);
```

---

## 📊 البيانات المحفوظة في Supabase:

### في جدول `auth.users`:
```sql
- id (UUID)
- email
- encrypted_password
- created_at
```

### في جدول `profiles`:
```sql
- id (UUID) → FK to auth.users
- email
- first_name
- last_name
- phone (nullable)
- date_of_birth
- location (JSONB)
- interests (JSONB)
- created_at
- updated_at
```

---

## ✅ Validation Summary:

### OnboardingScreen:
| Field | Required | Validation |
|-------|----------|------------|
| Full Name | ✅ | Not empty |
| Email | ✅ | Email format |
| Phone | ❌ | Optional |
| DOB | ✅ | 18+ years |
| Location | ✅ | Not empty |

### CreatePasswordScreen:
| Field | Required | Validation |
|-------|----------|------------|
| Password | ✅ | 8+ chars, number, letter, symbol |
| Confirm Password | ✅ | Match password |

---

## 🔄 التدفق التفصيلي:

```
User Opens App
    ↓
Splash Screen
    ↓
Not Authenticated → Explainer/Login
    ↓
User Clicks "Sign Up"
    ↓
┌─────────────────────────────────────┐
│ OnboardingScreen                    │
│ - Enter Full Name                   │
│ - Enter Email                       │
│ - Enter Phone (optional)            │
│ - Select Date of Birth              │
│ - Enter Location                    │
│ - Click CONTINUE                    │
└─────────────────────────────────────┘
    ↓
┌─────────────────────────────────────┐
│ CreatePasswordScreen                │
│ - Enter Password                    │
│ - Confirm Password                  │
│ - See Password Requirements         │
│ - Click CONTINUE                    │
└─────────────────────────────────────┘
    ↓
┌─────────────────────────────────────┐
│ OnboardingController.signUp()       │
│ 1. Validate all fields              │
│ 2. Call AuthController.signUp()    │
│ 3. Create user in Supabase          │
│ 4. Create profile record            │
│ 5. Update profile with extra data   │
│ 6. Show success message             │
│ 7. Navigate to Home                 │
└─────────────────────────────────────┘
    ↓
Home Screen (Dashboard)
    ↓
Profile Tab → See all user data from Supabase
```

---

## 🐛 Error Handling:

### Possible Errors:

1. **Email already exists:**
```dart
Error: "This email is already registered"
```

2. **Invalid email format:**
```dart
Error: "Please enter a valid email address"
```

3. **Weak password:**
```dart
Error: "Password does not meet requirements"
```

4. **Passwords don't match:**
```dart
Error: "Passwords do not match"
```

5. **Network error:**
```dart
Error: "An unexpected error occurred"
```

---

## 🧪 Testing Checklist:

### ✅ Happy Path:
- [ ] Fill all required fields
- [ ] Enter valid email
- [ ] Create strong password
- [ ] Confirm password matches
- [ ] Click CONTINUE
- [ ] See success message
- [ ] Navigate to Home
- [ ] See user data in Profile

### ❌ Error Cases:
- [ ] Leave fields empty → Error
- [ ] Invalid email → Error
- [ ] Weak password → Error
- [ ] Passwords don't match → Error
- [ ] Email already exists → Error

---

## 📝 Code Locations:

### Screens:
- `lib/features/onboarding/presentation/screens/onboarding_screen.dart`
- `lib/features/onboarding/presentation/screens/create_password_screen.dart`

### Controller:
- `lib/features/onboarding/presentation/controllers/onboarding_controller.dart`

### Auth:
- `lib/features/auth/presentation/controllers/auth_controller.dart`
- `lib/features/auth/data/services/auth_service.dart`

### Database:
- `supabase_tables.sql` (SQL schema)

---

## 🎯 Next Steps:

### Optional Screens (Currently Skipped):
1. ~~VerifyPhoneScreen~~ (تم تعطيله)
2. ~~UploadPhotoScreen~~ (تم تعطيله)
3. ~~SelectInterestScreen~~ (تم تعطيله)
4. ~~EnableLocationScreen~~ (تم تعطيله)
5. ~~SetNotificationScreen~~ (تم تعطيله)

### To Enable These Screens:
Update `signup_screen.dart` PageView to include them.

---

## ✅ Current Status:

- ✅ OnboardingScreen working
- ✅ CreatePasswordScreen working
- ✅ SignUp to Supabase working
- ✅ Profile creation working
- ✅ Data saved to database
- ✅ Navigation to Home working
- ✅ Profile data displayed

**Everything is working correctly! 🎉**
