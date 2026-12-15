import { ILLUSTRATIVE_TARIFF, Tariff } from './tariff';
import { TariffRepository } from './tariff.repository';

/**
 * تعريفة من الذاكرة تُستخدم عند عدم ضبط قاعدة البيانات، حتى يعمل
 * الخادم والاختبارات بدون Postgres.
 */
export class InMemoryTariffRepository implements TariffRepository {
  constructor(private readonly tariff: Tariff = ILLUSTRATIVE_TARIFF) {}

  async getActive(): Promise<Tariff> {
    return this.tariff;
  }
}
