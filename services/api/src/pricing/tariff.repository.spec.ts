import { ILLUSTRATIVE_TARIFF } from './tariff';
import { InMemoryTariffRepository } from './in-memory-tariff.repository';
import { mapTariffRow } from './tariff.repository';

describe('mapTariffRow', () => {
  it('converts NUMERIC strings from Postgres into numbers', () => {
    const tariff = mapTariffRow({
      base_fare_egp: '15.00',
      per_km_egp: '7.50',
      per_minute_egp: '1.50',
      minimum_fare_egp: '25.00',
      surge_multiplier: '1.00',
      commission_percent: '15.00',
    });

    expect(tariff.baseFareEgp).toBe(15);
    expect(tariff.perKmEgp).toBe(7.5);
    expect(tariff.minimumFareEgp).toBe(25);
    expect(tariff.commissionPercent).toBe(15);
  });

  it('rejects a row with a non numeric value', () => {
    expect(() =>
      mapTariffRow({
        base_fare_egp: 'abc',
        per_km_egp: '7.50',
        per_minute_egp: '1.50',
        minimum_fare_egp: '25.00',
        surge_multiplier: '1.00',
        commission_percent: '15.00',
      }),
    ).toThrow(/base_fare_egp/);
  });
});

describe('InMemoryTariffRepository', () => {
  it('returns the illustrative tariff when no database is configured', async () => {
    const repository = new InMemoryTariffRepository();
    await expect(repository.getActive()).resolves.toEqual(ILLUSTRATIVE_TARIFF);
  });
});
