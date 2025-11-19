# 🔧 حل مشكلة "Email address is invalid"

## المشكلة:
عند محاولة إنشاء حساب، تظهر رسالة: `Email address "ahmed@gmail.com" is invalid`

## الأسباب المحتملة:

### 1. **Email Confirmation مفعّل في Supabase** ⚠️
Supabase بشكل افتراضي يتطلب تأكيد البريد الإلكتروني.

**الحل:**
1. اذهب إلى Supabase Dashboard
2. اذهب إلى **Authentication** → **Email Templates**
3. ابحث عن **Confirm signup**
4. أو اذهب إلى **Settings** → **Authentication**
5. ابحث عن **Enable email confirmations**
6. قم بتعطيله (Disable) للتطوير

### 2. **Email Provider غير مهيأ** ⚠️
Supabase يحتاج SMTP لإرسال الإيميلات.

**الحل للتطوير:**
1. اذهب إلى **Authentication** → **Settings**
2. تحت **SMTP Settings**
3. استخدم **Supabase's built-in email service** (للتطوير فقط)

### 3. **Email Domain محظور** ⚠️
بعض الـ domains قد تكون محظورة.

**الحل:**
1. جرب email مختلف (مثل: `test@test.com`)
2. أو استخدم email حقيقي

### 4. **Email Format Issue** ⚠️
المشكلة قد تكون من format الإيميل.

**تم الحل في الكود:**
- ✅ تحويل الإيميل لـ lowercase
- ✅ إزالة المسافات (trim)
- ✅ Validation للـ format

## ✅ الحل السريع (للتطوير):

### في Supabase Dashboard:

1. **اذهب إلى Authentication → Providers**
   - تأكد أن Email provider مفعّل

2. **اذهب إلى Authentication → URL Configuration**
   - Site URL: `http://localhost:3000` (أو أي URL)
   - Redirect URLs: أضف `http://localhost:3000/**`

3. **اذهب إلى Authentication → Email Templates**
   - **Confirm signup**: عطّل "Enable email confirmations"
   - أو غيّر الـ template

4. **اذهب إلى Project Settings → API**
   - تأكد من الـ URL والـ Key صحيحة

## 🧪 للاختبار:

### استخدم هذه البيانات:
```
Email: test@example.com
Password: Test@123456
Name: Test User
```

### أو:
```
Email: ahmed.test@gmail.com
Password: Ahmed@123
Name: Ahmed Mohamed
```

## 📝 ملاحظات:

### 1. **Email Confirmation**
إذا كان مفعّل، المستخدم يحتاج:
- فتح الإيميل
- الضغط على رابط التأكيد
- ثم يمكنه تسجيل الدخول

### 2. **للإنتاج (Production)**
يجب تفعيل:
- ✅ Email confirmation
- ✅ SMTP settings
- ✅ Custom email templates

### 3. **للتطوير (Development)**
يمكن تعطيل:
- ❌ Email confirmation
- ❌ SMTP (استخدم built-in)

## 🔍 Debug Steps:

### 1. تحقق من Console:
```dart
print('Email: $email');
print('Error: ${authController.errorMessage}');
```

### 2. تحقق من Supabase Logs:
- اذهب إلى **Logs** في Dashboard
- ابحث عن authentication errors

### 3. جرب من Supabase Dashboard:
- اذهب إلى **Authentication** → **Users**
- اضغط **Add user**
- جرب إضافة user يدوياً
- إذا نجح، المشكلة من الكود
- إذا فشل، المشكلة من الإعدادات

## ⚙️ الإعدادات الموصى بها للتطوير:

```json
{
  "enable_email_confirmations": false,
  "enable_signup": true,
  "minimum_password_length": 6,
  "password_requirements": {
    "letters": true,
    "numbers": true,
    "symbols": true
  }
}
```

## 🚀 بعد الإصلاح:

1. ✅ أعد تشغيل التطبيق
2. ✅ جرب إنشاء حساب جديد
3. ✅ يجب أن يعمل بدون مشاكل!

## 📞 إذا استمرت المشكلة:

1. تأكد من تنفيذ SQL للـ profiles table
2. تأكد من الـ URL والـ Key صحيحة
3. تحقق من Supabase Logs
4. جرب email مختلف تماماً
