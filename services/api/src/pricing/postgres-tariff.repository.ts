import { Pool } from 'pg';

import { Tariff } from './tariff';
import { TariffRepository, TariffRow, mapTariffRow } from './tariff.repository';

const ACTIVE_TARIFF_SQL = `
  SELECT base_fare_egp, per_km_egp, per_minute_egp,
         minimum_fare_egp, surge_multiplier, commission_percent
  FROM tariffs
  WHERE active = TRUE AND effective_from <= NOW()
  ORDER BY effective_from DESC
  LIMIT 1
`;

/** التعريفة السارية من جدول tariffs في Postgres. */
export class PostgresTariffRepository implements TariffRepository {
  constructor(private readonly pool: Pool) {}

  async getActive(): Promise<Tariff> {
    const result = await this.pool.query<TariffRow>(ACTIVE_TARIFF_SQL);
    const row = result.rows[0];
    if (!row) {
      throw new Error('no active tariff in database');
    }
    return mapTariffRow(row);
  }
}
