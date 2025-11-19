-- Test script for water_companies table

-- 1. Check table structure
SELECT 
    column_name, 
    data_type, 
    is_nullable,
    column_default
FROM information_schema.columns 
WHERE table_name = 'water_companies' 
AND table_schema = 'public'
ORDER BY ordinal_position;

-- 2. Test simple insert
INSERT INTO public.water_companies (
    name, 
    phone_number, 
    price_per_gallon, 
    address
) VALUES (
    'شركة اختبار', 
    '01111111111', 
    30.00, 
    'عنوان اختبار'
);

-- 3. Check if insert worked
SELECT * FROM public.water_companies 
WHERE name = 'شركة اختبار';

-- 4. Test insert with all fields
INSERT INTO public.water_companies (
    name, 
    icon_path,
    phone_number, 
    price_per_gallon, 
    address,
    rating,
    is_available
) VALUES (
    'شركة اختبار كاملة', 
    'assets/images/test.png',
    '01222222222', 
    35.00, 
    'عنوان اختبار كامل',
    4.8,
    true
);

-- 5. Check all records
SELECT 
    id,
    name,
    icon_path,
    phone_number,
    price_per_gallon,
    address,
    rating,
    is_available,
    created_at,
    updated_at
FROM public.water_companies 
ORDER BY created_at DESC;

-- 6. Clean up test data
DELETE FROM public.water_companies 
WHERE name IN ('شركة اختبار', 'شركة اختبار كاملة');
