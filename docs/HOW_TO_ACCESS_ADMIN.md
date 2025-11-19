# 🔑 كيفية الوصول لصفحات الأدمن

## الخطوات السريعة:

### 1️⃣ إعداد قاعدة البيانات
```bash
# في Supabase Dashboard → SQL Editor
# شغّل ملف: admin_setup.sql
```

### 2️⃣ جعل حسابك Admin
```sql
-- في Supabase SQL Editor
-- أولاً: اعرف User ID الخاص بك
SELECT id, email FROM auth.users;

-- ثانياً: اجعل حسابك admin (استبدل YOUR_USER_ID)
UPDATE profiles 
SET role = 'admin' 
WHERE id = 'YOUR_USER_ID';

-- ثالثاً: تأكد من التحديث
SELECT id, email, role FROM profiles WHERE role = 'admin';
```

### 3️⃣ الوصول للـ Admin Dashboard

#### الطريقة 1: من Profile → Settings
1. افتح التطبيق
2. اذهب إلى **Profile** (من Bottom Navigation)
3. اضغط على تاب **Settings**
4. في أعلى الصفحة ستجد قسم **Admin** (بلون بنفسجي)
5. اضغط على **Admin Dashboard**

#### الطريقة 2: مباشرة من الكود
```dart
// في أي مكان في التطبيق
Get.toNamed(AppRoutes.adminDashboard);
```

## 📱 ما ستراه:

### إذا كنت Admin:
✅ سيظهر قسم "Admin" في Settings باللون البنفسجي
✅ يمكنك الدخول للـ Dashboard
✅ يمكنك إضافة وإدارة السكن

### إذا لم تكن Admin:
❌ لن يظهر قسم Admin في Settings
❌ إذا حاولت الدخول مباشرة، ستظهر رسالة "Access Denied"

## 🎨 شكل الزر في Settings:

```
┌─────────────────────────────────────┐
│ 👤 Admin                            │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ 🛡️  Admin Dashboard             │ │
│ │     Manage housing listings  →  │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘
```

## 🔐 الأمان:

- ✅ الزر يظهر فقط للـ Admins
- ✅ التحقق من الصلاحيات في الـ Backend
- ✅ RLS Policies في Supabase
- ✅ رسالة Access Denied للمستخدمين العاديين

## 🚀 بعد الدخول:

من Admin Dashboard يمكنك:
1. **عرض الإحصائيات** - إجمالي السكن والمتاح
2. **إضافة سكن جديد** - نموذج كامل مع صور
3. **عرض جميع السكن** - قائمة بكل العقارات
4. **حذف سكن** - إدارة العقارات

## ❓ استكشاف الأخطاء:

### الزر لا يظهر في Settings:
- تأكد أنك شغلت `admin_setup.sql`
- تأكد أن `role = 'admin'` في جدول profiles
- أعد تشغيل التطبيق

### "Access Denied":
- تحقق من User ID الصحيح
- تأكد من تحديث الـ role في database
- راجع Console logs

### الصفحة لا تفتح:
- تأكد من إضافة الـ routes في `app_routes.dart`
- تحقق من الـ imports
- راجع أي أخطاء في Console

## 📞 ملاحظات:

- يمكنك جعل أكثر من مستخدم admin
- الـ role يتم حفظه في database
- التحقق يتم في كل مرة تفتح Settings
- الصلاحيات محمية على مستوى Database

---

✨ الآن يمكنك إدارة السكن بسهولة من Admin Dashboard!
