# نظام الخدمات الشامل - دليل التطوير والاستخدام

## 🎯 نظرة عامة

تم تطوير نظام شامل لإدارة جميع فئات الخدمات في التطبيق مع تصميم عصري وحديث يدعم:

### 📋 الفئات المتاحة:
1. **💧 المياه (Water)** - شركات توصيل المياه
2. **🔧 الصناعيين (Industrials)** - سباكين، كهربائيين، نجارين، إلخ
3. **🍽️ المطاعم (Restaurants)** - مطاعم مع خدمة التوصيل
4. **🛒 السوبر ماركت (Supermarkets)** - متاجر البقالة والسوبر ماركت
5. **🚌 النقل (Transport)** - سائقين ووسائل النقل
6. **🏥 الرعاية الصحية (Healthcare)** - صيدليات، مستشفيات، معامل

## 🏗️ هيكل النظام

### 📁 هيكل الملفات

```
lib/features/services/
├── data/
│   ├── models/
│   │   ├── water_company_model.dart
│   │   ├── industrial_model.dart
│   │   ├── restaurant_model.dart
│   │   ├── supermarket_model.dart
│   │   ├── transport_model.dart
│   │   └── healthcare_model.dart
│   └── services/
│       ├── general_services_service.dart
│       ├── water_companies_service.dart
│       ├── industrials_service.dart
│       ├── restaurants_service.dart
│       ├── supermarkets_service.dart
│       ├── transport_service.dart
│       └── healthcare_service.dart
└── presentation/
    └── screens/
        ├── services_screen.dart (الشاشة الرئيسية)
        └── water_companies_screen.dart

lib/features/admin/presentation/
├── controllers/
│   ├── general_services_controller.dart
│   ├── water_companies_controller.dart
│   └── industrials_controller.dart
└── screens/
    ├── admin_dashboard_screen.dart
    ├── admin_water_companies_screen.dart
    └── add_industrial_screen.dart
```

## 🎨 التصميم والألوان

### 🌈 لوحة الألوان المستخدمة:
- **💧 المياه**: `#4A90E2` (أزرق)
- **🔧 الصناعيين**: `#8E8E93` (رمادي)
- **🍽️ المطاعم**: `#FF6B35` (برتقالي محمر)
- **🛒 السوبر ماركت**: `#4CD964` (أخضر)
- **🚌 النقل**: `#FF9500` (برتقالي)
- **🏥 الرعاية الصحية**: `#5AC8FA` (أزرق فاتح)

### 🎯 مبادئ التصميم:
- **Material Design 3** مع تخصيصات عربية
- **تصميم متجاوب** يعمل على جميع الأحجام
- **ألوان متناسقة** مع هوية التطبيق
- **أيقونات واضحة** ومعبرة
- **تجربة مستخدم سلسة** مع انتقالات ناعمة

## 🗄️ قاعدة البيانات

### 📊 الجداول المنشأة:

#### 1. جدول المياه (water_companies)
```sql
- id (UUID)
- name (VARCHAR)
- icon_path (VARCHAR)
- phone_number (VARCHAR)
- price_per_gallon (DECIMAL)
- address (TEXT)
- rating (DECIMAL)
- is_available (BOOLEAN)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

#### 2. جدول الصناعيين (industrials)
```sql
- id (UUID)
- name (VARCHAR)
- profession (VARCHAR) -- المهنة
- phone_number (VARCHAR)
- address (TEXT)
- icon_path (VARCHAR)
- rating (DECIMAL)
- is_available (BOOLEAN)
- description (TEXT)
- services (TEXT[]) -- مصفوفة الخدمات
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

#### 3. جدول المطاعم (restaurants)
```sql
- id (UUID)
- name (VARCHAR)
- phone_number (VARCHAR)
- address (TEXT)
- icon_path (VARCHAR)
- rating (DECIMAL)
- is_available (BOOLEAN)
- description (TEXT)
- cuisine (VARCHAR) -- نوع المطبخ
- opening_hours (VARCHAR)
- has_delivery (BOOLEAN)
- delivery_fee (DECIMAL)
- specialties (TEXT[])
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

#### 4. جدول السوبر ماركت (supermarkets)
```sql
- id (UUID)
- name (VARCHAR)
- phone_number (VARCHAR)
- address (TEXT)
- icon_path (VARCHAR)
- rating (DECIMAL)
- is_available (BOOLEAN)
- description (TEXT)
- opening_hours (VARCHAR)
- has_delivery (BOOLEAN)
- delivery_fee (DECIMAL)
- categories (TEXT[]) -- فئات المنتجات
- has_online_ordering (BOOLEAN)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

#### 5. جدول النقل (transport)
```sql
- id (UUID)
- driver_name (VARCHAR)
- phone_number (VARCHAR)
- vehicle_type (VARCHAR)
- route (TEXT)
- icon_path (VARCHAR)
- rating (DECIMAL)
- is_available (BOOLEAN)
- description (TEXT)
- schedule (TEXT[]) -- المواعيد
- price_per_km (DECIMAL)
- license_plate (VARCHAR)
- capacity (INTEGER)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

#### 6. جدول الرعاية الصحية (healthcare)
```sql
- id (UUID)
- name (VARCHAR)
- type (VARCHAR) -- صيدلية، مستشفى، معمل
- phone_number (VARCHAR)
- address (TEXT)
- icon_path (VARCHAR)
- rating (DECIMAL)
- is_available (BOOLEAN)
- description (TEXT)
- opening_hours (VARCHAR)
- has_emergency_service (BOOLEAN)
- specialties (TEXT[])
- accepts_insurance (BOOLEAN)
- doctor_name (VARCHAR)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

## 🚀 كيفية الإعداد

### 1. إعداد قاعدة البيانات
```sql
-- تشغيل الملف في Supabase SQL Editor
\i sql/create_all_services_tables.sql
```

### 2. التحقق من الجداول
```sql
-- التحقق من إنشاء جميع الجداول
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('water_companies', 'industrials', 'restaurants', 'supermarkets', 'transport', 'healthcare');
```

## 👨‍💼 للأدمن - كيفية الاستخدام

### 📱 الوصول لإدارة الخدمات:
1. تسجيل الدخول كأدمن
2. الانتقال إلى لوحة التحكم
3. اختيار الفئة المراد إدارتها

### ➕ إضافة عنصر جديد:
1. الضغط على زر "+" أو "إضافة"
2. ملء البيانات المطلوبة
3. اختيار الأيقونة المناسبة
4. تحديد حالة التوفر
5. حفظ البيانات

### ✏️ تعديل عنصر موجود:
1. الضغط على "تعديل" للعنصر
2. تحديث البيانات
3. حفظ التغييرات

### 🗑️ حذف عنصر:
1. الضغط على "حذف"
2. تأكيد الحذف

## 👥 للمستخدمين - كيفية الاستخدام

### 🔍 تصفح الخدمات:
1. الانتقال إلى قسم "الخدمات"
2. اختيار الفئة المطلوبة
3. تصفح القائمة أو البحث

### 📞 التواصل:
- الضغط على زر الهاتف للاتصال المباشر
- عرض التفاصيل والعنوان
- مشاهدة التقييمات

### 🔎 البحث والفلترة:
- البحث بالاسم أو العنوان
- فلترة حسب التوفر
- ترتيب حسب التقييم

## 🛠️ التطوير المستقبلي

### ✅ المكتمل:
- [x] نماذج البيانات لجميع الفئات
- [x] خدمات Supabase
- [x] Controllers أساسية
- [x] قواعد البيانات
- [x] شاشة إضافة الصناعيين
- [x] تكامل لوحة الأدمن

### 🔄 قيد التطوير:
- [ ] شاشات عرض المستخدمين لكل فئة
- [ ] شاشات إدارة الأدمن المتبقية
- [ ] نظام التقييمات والمراجعات
- [ ] نظام الإشعارات
- [ ] خرائط ومواقع GPS

### 🎯 المخطط له:
- [ ] نظام الحجز والطلبات
- [ ] دفع إلكتروني
- [ ] تتبع الطلبات
- [ ] نظام الولاء والنقاط
- [ ] تحليلات وتقارير

## 🔧 استكشاف الأخطاء

### مشاكل شائعة:
1. **خطأ في الاتصال بقاعدة البيانات**
   - تحقق من إعدادات Supabase
   - تأكد من صحة الـ API Keys

2. **البيانات لا تظهر**
   - تحقق من وجود البيانات في الجداول
   - تأكد من صحة RLS policies

3. **أخطاء في النماذج**
   - تحقق من validation rules
   - تأكد من صحة أسماء الحقول

### حلول سريعة:
```sql
-- إعادة تعيين البيانات التجريبية
DELETE FROM public.industrials;
-- ثم تشغيل INSERT statements من الملف
```

## 📞 الدعم الفني

للمساعدة في التطوير أو حل المشاكل:
- مراجعة الكود في المجلدات المحددة
- فحص logs التطبيق
- التحقق من Supabase Dashboard
- مراجعة هذا الدليل للتفاصيل

---

**تم إنشاؤه بواسطة**: فريق التطوير  
**آخر تحديث**: نوفمبر 2025  
**الإصدار**: 1.0.0
