/**
 * معاملات التسعير. القيم هنا مثال توضيحي فقط وليست تعريفة معتمدة:
 * التعريفة الفعلية تأتي من إعدادات الإدارة في قاعدة البيانات.
 */
export interface Tariff {
  baseFareEgp: number;
  perKmEgp: number;
  perMinuteEgp: number;
  minimumFareEgp: number;
  surgeMultiplier: number;
  commissionPercent: number;
}

export const ILLUSTRATIVE_TARIFF: Tariff = {
  baseFareEgp: 15,
  perKmEgp: 7.5,
  perMinuteEgp: 1.5,
  minimumFareEgp: 25,
  surgeMultiplier: 1,
  commissionPercent: 15,
};

export interface FareBreakdown {
  fareEgp: number;
  commissionEgp: number;
  driverEarningsEgp: number;
}

/**
 * حساب السعر الثابت للرحلة. السعر يُقرب إلى أقرب نصف جنيه،
 * ولا ينزل أبدا تحت الحد الأدنى المعتمد.
 */
export function quoteFixedPrice(
  tariff: Tariff,
  distanceKm: number,
  durationMinutes: number,
): FareBreakdown {
  const raw =
    (tariff.baseFareEgp +
      tariff.perKmEgp * distanceKm +
      tariff.perMinuteEgp * durationMinutes) *
    tariff.surgeMultiplier;

  const withMinimum = Math.max(raw, tariff.minimumFareEgp);
  const fareEgp = Math.round(withMinimum * 2) / 2;
  const commissionEgp = Math.round(fareEgp * tariff.commissionPercent) / 100;
  const driverEarningsEgp = Math.round((fareEgp - commissionEgp) * 100) / 100;

  return { fareEgp, commissionEgp, driverEarningsEgp };
}
