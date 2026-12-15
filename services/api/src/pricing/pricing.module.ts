import { Module } from '@nestjs/common';
import { Pool } from 'pg';

import { InMemoryTariffRepository } from './in-memory-tariff.repository';
import { PostgresTariffRepository } from './postgres-tariff.repository';
import { PricingController } from './pricing.controller';
import { PricingService } from './pricing.service';
import { TARIFF_REPOSITORY } from './tariff.repository';

@Module({
  controllers: [PricingController],
  providers: [
    PricingService,
    {
      provide: TARIFF_REPOSITORY,
      useFactory: () => {
        const connectionString = process.env.DATABASE_URL;
        if (!connectionString) {
          return new InMemoryTariffRepository();
        }
        return new PostgresTariffRepository(new Pool({ connectionString }));
      },
    },
  ],
  exports: [PricingService],
})
export class PricingModule {}
