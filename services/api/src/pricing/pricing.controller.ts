import { Body, Controller, Post } from '@nestjs/common';

import { PricingService, RideQuote } from './pricing.service';

interface QuoteRequestDto {
  distanceKm?: number | string;
  durationMinutes?: number | string;
}

@Controller('pricing')
export class PricingController {
  constructor(private readonly pricingService: PricingService) {}

  @Post('quote')
  quote(@Body() body: QuoteRequestDto): Promise<RideQuote> {
    return this.pricingService.quote({
      distanceKm: Number(body?.distanceKm ?? 0),
      durationMinutes: Number(body?.durationMinutes ?? 0),
    });
  }
}
