import { Tariff } from './tariff';

export const TARIFF_REPOSITORY = 'TARIFF_REPOSITORY';

/** مصدر التعريفة السارية. */
export interface TariffRepository {
  getActive(): Promise<Tariff>;
}

/** صف جدول tariffs كما يعود من قاعدة البيانات. */
export interface TariffRow {
  base_fare_egp: string | number;
  per_km_egp: string | number;
  per_minute_egp: string | number;
  minimum_fare_egp: string | number;
  surge_multiplier: string | number;
  commission_percent: string | number;
}

/**
 * تحويل صف قاعدة البيانات إلى تعريفة. أعمدة NUMERIC ترجع كنصوص،
 * فنحوّلها إلى أرقام هنا بدل الاعتماد على تحويل ضمني.
 */
export function mapTariffRow(row: TariffRow): Tariff {
  const toNumber = (value: string | number, field: string): number => {
    const parsed = typeof value === 'number' ? value : Number(value);
    if (!Number.isFinite(parsed)) {
      throw new Error(`tariff field ${field} is not a number`);
    }
    return parsed;
  };

  return {
    baseFareEgp: toNumber(row.base_fare_egp, 'base_fare_egp'),
    perKmEgp: toNumber(row.per_km_egp, 'per_km_egp'),
    perMinuteEgp: toNumber(row.per_minute_egp, 'per_minute_egp'),
    minimumFareEgp: toNumber(row.minimum_fare_egp, 'minimum_fare_egp'),
    surgeMultiplier: toNumber(row.surge_multiplier, 'surge_multiplier'),
    commissionPercent: toNumber(row.commission_percent, 'commission_percent'),
  };
}
