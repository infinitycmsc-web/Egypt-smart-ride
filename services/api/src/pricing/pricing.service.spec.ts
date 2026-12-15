import { BadRequestException } from '@nestjs/common';

import { InMemoryTariffRepository } from './in-memory-tariff.repository';
import { PricingService } from './pricing.service';
import { ILLUSTRATIVE_TARIFF } from './tariff';

describe('PricingService', () => {
  const service = new PricingService(new InMemoryTariffRepository());

  it('charges the minimum fare for a very short ride', async () => {
    const quote = await service.quote({ distanceKm: 0.2, durationMinutes: 1 });
    expect(quote.fareEgp).toBe(25);
  });

  it('increases the fare with distance and time', async () => {
    const short = await service.quote({ distanceKm: 3, durationMinutes: 8 });
    const long = await service.quote({ distanceKm: 12, durationMinutes: 30 });
    expect(long.fareEgp).toBeGreaterThan(short.fareEgp);
  });

  it('splits the fare into commission and driver earnings without losing money', async () => {
    const quote = await service.quote({ distanceKm: 10, durationMinutes: 25 });
    expect(quote.commissionEgp + quote.driverEarningsEgp).toBeCloseTo(
      quote.fareEgp,
      2,
    );
  });

  it('rounds the fare to the nearest half pound', async () => {
    const quote = await service.quote({ distanceKm: 7.3, durationMinutes: 19 });
    expect((quote.fareEgp * 2) % 1).toBe(0);
  });

  it('rejects negative input', async () => {
    await expect(
      service.quote({ distanceKm: -1, durationMinutes: 5 }),
    ).rejects.toBeInstanceOf(BadRequestException);
    await expect(
      service.quote({ distanceKm: 5, durationMinutes: -5 }),
    ).rejects.toBeInstanceOf(BadRequestException);
  });

  it('reads the active tariff from the repository', async () => {
    const quote = await service.quote({ distanceKm: 10, durationMinutes: 20 });
    expect(quote.tariff).toEqual(ILLUSTRATIVE_TARIFF);
  });

  it('uses a tariff passed in place of the stored one', async () => {
    const quote = await service.quote(
      { distanceKm: 10, durationMinutes: 20 },
      {
        baseFareEgp: 0,
        perKmEgp: 10,
        perMinuteEgp: 0,
        minimumFareEgp: 0,
        surgeMultiplier: 1,
        commissionPercent: 20,
      },
    );
    expect(quote.fareEgp).toBe(100);
    expect(quote.commissionEgp).toBe(20);
    expect(quote.driverEarningsEgp).toBe(80);
  });
});
