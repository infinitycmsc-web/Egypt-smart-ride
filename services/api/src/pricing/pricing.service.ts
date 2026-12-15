import { BadRequestException, Inject, Injectable } from '@nestjs/common';

import { FareBreakdown, Tariff, quoteFixedPrice } from './tariff';
import { TARIFF_REPOSITORY, TariffRepository } from './tariff.repository';

export interface QuoteInput {
  distanceKm: number;
  durationMinutes: number;
}

export interface RideQuote extends FareBreakdown {
  distanceKm: number;
  durationMinutes: number;
  tariff: Tariff;
}

@Injectable()
export class PricingService {
  constructor(
    @Inject(TARIFF_REPOSITORY)
    private readonly tariffs: TariffRepository,
  ) {}

  async quote(input: QuoteInput, tariffOverride?: Tariff): Promise<RideQuote> {
    const { distanceKm, durationMinutes } = input;

    if (!Number.isFinite(distanceKm) || distanceKm < 0) {
      throw new BadRequestException('distanceKm must be a number of 0 or more');
    }
    if (!Number.isFinite(durationMinutes) || durationMinutes < 0) {
      throw new BadRequestException(
        'durationMinutes must be a number of 0 or more',
      );
    }

    const tariff = tariffOverride ?? (await this.tariffs.getActive());
    const breakdown = quoteFixedPrice(tariff, distanceKm, durationMinutes);
    return { ...breakdown, distanceKm, durationMinutes, tariff };
  }
}
