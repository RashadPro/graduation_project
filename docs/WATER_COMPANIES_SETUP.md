# إعداد نظام شركات المياه مع Supabase

## 1. إعداد قاعدة البيانات

### تشغيل SQL Script
قم بتشغيل الملف `sql/create_water_companies_table.sql` في Supabase SQL Editor:

```sql
-- سيتم إنشاء:
-- 1. جدول water_companies
-- 2. الفهارس للأداء الأمثل
-- 3. سياسات الأمان (RLS)
-- 4. بيانات تجريبية
```

### هيكل الجدول
```sql
water_companies (
    id UUID PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    iconPath VARCHAR(500),
    phoneNumber VARCHAR(20) NOT NULL,
    pricePerGallon DECIMAL(10,2) NOT NULL,
    address TEXT NOT NULL,
    rating DECIMAL(3,2) DEFAULT 0.0,
    isAvailable BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
)
```

## 2. المميزات المتاحة

### للمستخدمين:
- ✅ عرض قائمة شركات المياه
- ✅ البحث بالاسم والعنوان
- ✅ عرض السعر والتقييم
- ✅ الاتصال المباشر بالشركات
- ✅ فلترة الشركات المتاحة

### للأدمن:
- ✅ إضافة شركات جديدة
- ✅ تعديل بيانات الشركات
- ✅ حذف الشركات
- ✅ تبديل حالة التوفر
- ✅ عرض الإحصائيات

## 3. الملفات المهمة

### Models
- `lib/features/services/data/models/water_company_model.dart`

### Services
- `lib/features/services/data/services/water_companies_service.dart`

### Controllers
- `lib/features/admin/presentation/controllers/water_companies_controller.dart`

### Screens
- `lib/features/services/presentation/screens/water_companies_screen.dart` (للمستخدمين)
- `lib/features/admin/presentation/screens/admin_water_companies_screen.dart` (للأدمن)
- `lib/features/admin/presentation/screens/add_water_company_screen.dart` (إضافة/تعديل)

## 4. كيفية الاستخدام

### للمستخدمين:
1. انتقل إلى قسم الخدمات
2. اضغط على "Water"
3. تصفح قائمة الشركات
4. استخدم البحث للعثور على شركة معينة
5. اضغط على زر الهاتف للاتصال

### للأدمن:
1. ادخل إلى لوحة تحكم الأدمن
2. اضغط على "Water Companies"
3. اضغط على "+" لإضافة شركة جديدة
4. أو اضغط على "تعديل"/"حذف" لإدارة الشركات الموجودة

## 5. API Methods

### WaterCompaniesService:
```dart
// جلب جميع الشركات
getAllWaterCompanies()

// جلب الشركات المتاحة فقط
getAvailableWaterCompanies()

// إضافة شركة جديدة
addWaterCompany(WaterCompany company)

// تحديث شركة
updateWaterCompany(String id, WaterCompany company)

// حذف شركة
deleteWaterCompany(String id)

// البحث في الشركات
searchWaterCompanies(String query)

// فلترة بحسب السعر
getWaterCompaniesByPriceRange(double min, double max)

// إحصائيات الشركات
getWaterCompaniesStats()

// تبديل حالة التوفر
toggleAvailability(String id)
```

## 6. الأمان

### Row Level Security (RLS):
- ✅ جميع المستخدمين يمكنهم القراءة
- ✅ المستخدمين المسجلين فقط يمكنهم الإضافة/التعديل/الحذف
- ✅ تحديث تلقائي لـ updated_at

## 7. الاختبار

### بيانات تجريبية:
تم إدراج 5 شركات مياه تجريبية تلقائياً عند تشغيل SQL Script.

### التحقق من العمل:
1. تأكد من إنشاء الجدول في Supabase
2. تحقق من وجود البيانات التجريبية
3. اختبر العمليات من التطبيق

## 8. استكشاف الأخطاء

### مشاكل شائعة:
- **خطأ في الاتصال**: تحقق من إعدادات Supabase
- **خطأ في الصلاحيات**: تأكد من تفعيل RLS policies
- **بيانات لا تظهر**: تحقق من وجود البيانات في الجدول

### حلول:
```sql
-- للتحقق من البيانات
SELECT * FROM public.water_companies;

-- لإعادة تعيين الصلاحيات
DROP POLICY IF EXISTS "Allow read access to all users" ON public.water_companies;
-- ثم أعد تشغيل SQL script
```
