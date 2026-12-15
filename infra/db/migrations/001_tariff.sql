-- جدول التعريفة: مصدر واحد للسعر، والإدارة تغيّره بدون نشر كود جديد.
CREATE TABLE IF NOT EXISTS tariffs (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  base_fare_egp NUMERIC(10, 2) NOT NULL,
  per_km_egp NUMERIC(10, 2) NOT NULL,
  per_minute_egp NUMERIC(10, 2) NOT NULL,
  minimum_fare_egp NUMERIC(10, 2) NOT NULL,
  surge_multiplier NUMERIC(4, 2) NOT NULL DEFAULT 1.00,
  commission_percent NUMERIC(5, 2) NOT NULL,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  effective_from TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- تعريفة تجريبية واحدة للقاهرة الكبرى. تُستبدل بتعريفة معتمدة قبل التشغيل.
INSERT INTO tariffs (
  name, base_fare_egp, per_km_egp, per_minute_egp,
  minimum_fare_egp, surge_multiplier, commission_percent
)
SELECT 'القاهرة الكبرى - تعريفة تجريبية', 15.00, 7.50, 1.50, 25.00, 1.00, 15.00
WHERE NOT EXISTS (SELECT 1 FROM tariffs);
