-- إضافة عمود full_name إلى جدول profiles
-- يمكن أن يكون generated column أو عمود عادي

-- الخيار 1: عمود محسوب تلقائياً (Generated Column)
ALTER TABLE profiles 
ADD COLUMN full_name text GENERATED ALWAYS AS (
  COALESCE(first_name || ' ' || last_name, first_name, last_name, email)
) STORED;

-- أو الخيار 2: عمود عادي مع trigger للتحديث التلقائي
-- ALTER TABLE profiles ADD COLUMN full_name text;
-- 
-- CREATE OR REPLACE FUNCTION update_full_name()
-- RETURNS TRIGGER AS $$
-- BEGIN
--   NEW.full_name := COALESCE(NEW.first_name || ' ' || NEW.last_name, NEW.first_name, NEW.last_name, NEW.email);
--   RETURN NEW;
-- END;
-- $$ LANGUAGE plpgsql;
-- 
-- CREATE TRIGGER update_full_name_trigger
-- BEFORE INSERT OR UPDATE ON profiles
-- FOR EACH ROW
-- EXECUTE FUNCTION update_full_name();

-- تحديث السجلات الموجودة (للخيار 2 فقط)
-- UPDATE profiles 
-- SET full_name = COALESCE(first_name || ' ' || last_name, first_name, last_name, email);
