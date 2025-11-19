# 🎨 Admin Dashboard - دليل الاستخدام

## نظرة عامة
تم إنشاء Admin Dashboard احترافي وعصري لإدارة بيانات السكن في التطبيق. التصميم responsive ويعمل على جميع الأحجام.

## ✨ المميزات

### 1. Dashboard الرئيسي
- عرض إحصائيات سريعة (إجمالي السكن، المتاح)
- Quick Actions للوصول السريع
- عرض آخر السكن المضاف
- تصميم عصري مع gradients وألوان جذابة

### 2. إضافة سكن جديد
- نموذج شامل لإدخال جميع البيانات
- رفع صور متعددة
- اختيار نوع العقار
- إضافة المرافق (Amenities)
- Validation كامل للبيانات

### 3. عرض وإدارة السكن
- قائمة بجميع السكن المضاف
- عرض تفاصيل كل عقار
- إمكانية الحذف
- تصميم Cards جذاب مع صور

## 📋 خطوات الإعداد

### 1️⃣ تشغيل SQL Setup
```bash
# في Supabase Dashboard → SQL Editor
# شغّل ملف: admin_setup.sql
```

هذا سيقوم بـ:
- إنشاء جدول `housing`
- إضافة عمود `role` في جدول `profiles`
- إعداد RLS Policies
- إنشاء Indexes للأداء

### 2️⃣ جعل حسابك Admin
```sql
-- في SQL Editor، شغّل هذا الأمر بعد استبدال YOUR_USER_ID
UPDATE profiles 
SET role = 'admin' 
WHERE id = 'YOUR_USER_ID';

-- لمعرفة User ID الخاص بك:
SELECT id, email FROM auth.users;
```

### 3️⃣ إضافة Route للـ Admin Dashboard
في ملف routes الخاص بك، أضف:
```dart
import 'package:nudge/features/admin/presentation/screens/admin_dashboard_screen.dart';

// في AppRoutes class
static const String adminDashboard = '/admin-dashboard';

// في getPages
GetPage(
  name: AppRoutes.adminDashboard,
  page: () => const AdminDashboardScreen(),
),
```

### 4️⃣ إضافة زر للوصول للـ Dashboard
في Settings أو Profile، أضف:
```dart
// مثال في Settings
if (isAdmin) // تحقق من أن المستخدم admin
  ListTile(
    leading: Icon(Icons.admin_panel_settings),
    title: Text('Admin Dashboard'),
    onTap: () => Get.toNamed(AppRoutes.adminDashboard),
  ),
```

## 🎯 كيفية الاستخدام

### إضافة سكن جديد:
1. افتح Admin Dashboard
2. اضغط على "Add Housing"
3. املأ البيانات:
   - العنوان والوصف
   - السعر والموقع
   - عدد الغرف والحمامات
   - المساحة ونوع العقار
   - اختر المرافق المتاحة
4. أضف صور (على الأقل صورة واحدة)
5. اضغط "Add Housing"

### عرض وإدارة السكن:
1. من Dashboard، اضغط "View All"
2. ستظهر قائمة بجميع السكن
3. يمكنك:
   - عرض التفاصيل
   - حذف سكن
   - تحديث الحالة (قريباً)

## 📱 التصميم Responsive

التصميم يتكيف مع جميع أحجام الشاشات:
- **Mobile**: عرض عمودي واحد
- **Tablet**: عرض عمودين
- **Desktop**: عرض متعدد الأعمدة

## 🎨 الألوان والتصميم

### نظام الألوان:
- **Primary**: Purple (`AppColors.purpleButton`)
- **Success**: Green (`AppColors.appGreen`)
- **Error**: Red (`AppColors.appRed`)
- **Neutral**: Gray shades

### مكونات التصميم:
- Cards مع shadows خفيفة
- Rounded corners (12-16px)
- Gradients للـ headers
- Icons ملونة
- Chips للتفاصيل

## 🔐 الأمان

### RLS Policies:
- ✅ أي شخص يمكنه رؤية السكن المتاح
- ✅ فقط Admins يمكنهم إضافة/تعديل/حذف
- ✅ التحقق من الصلاحيات على مستوى Database

### Frontend Protection:
- التحقق من `isAdmin` قبل عرض الصفحات
- رسالة "Access Denied" للمستخدمين العاديين

## 📊 البيانات المطلوبة

### حقول إلزامية:
- Title (العنوان)
- Price (السعر)
- Location (الموقع)
- Images (صورة واحدة على الأقل)

### حقول اختيارية:
- Description
- Address
- Bedrooms/Bathrooms
- Area
- Property Type
- Amenities

## 🚀 التطوير المستقبلي

### قريباً:
- [ ] تعديل بيانات السكن
- [ ] البحث والفلترة
- [ ] رفع صور من الكاميرا
- [ ] إضافة موقع على الخريطة
- [ ] إحصائيات متقدمة
- [ ] تصدير البيانات

## 🐛 استكشاف الأخطاء

### "Access Denied"
- تأكد أن حسابك مضبوط كـ admin في database
- تحقق من `role = 'admin'` في جدول profiles

### "Failed to add housing"
- تأكد من تشغيل `admin_setup.sql`
- تحقق من RLS Policies
- راجع Console logs للتفاصيل

### الصور لا تظهر
- تأكد من إنشاء bucket `avatars` في Storage
- تحقق من Storage Policies
- تأكد من رفع الصور بنجاح

## 📞 الدعم

إذا واجهت أي مشكلة:
1. راجع Console logs
2. تحقق من Supabase Dashboard
3. راجع هذا الدليل
4. تحقق من ملفات SQL

---

تم التصميم بـ ❤️ باستخدام Flutter & Supabase
