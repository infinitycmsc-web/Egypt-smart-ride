import { BadRequestException, Injectable } from '@nestjs/common';

import {
  FareBreakdown,
  ILLUSTRATIVE_TARIFF,
  Tariff,
  quoteFixedPrice,
} from './tariff';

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
  private readonly tariff: Tariff = ILLUSTRATIVE_TARIFF;

  quote(input: QuoteInput, tariff: Tariff = this.tariff): RideQuote {
    const { distanceKm, durationMinutes } = input;

    if (!Number.isFinite(distanceKm) || distanceKm < 0) {
      throw new BadRequestException('distanceKm must be a number of 0 or more');
    }
    if (!Number.isFinite(durationMinutes) || durationMinutes < 0) {
      throw new BadRequestException(
        'durationMinutes must be a number of 0 or more',
      );
    }

    const breakdown = quoteFixedPrice(tariff, distanceKm, durationMinutes);
    return { ...breakdown, distanceKm, durationMinutes, tariff };
  }
}
