import { Controller, Get } from '@nestjs/common';

/// فحص بسيط للتأكد أن الخدمة تعمل، يستخدمه النشر والمراقبة.
@Controller('health')
export class HealthController {
  @Get()
  check(): { status: string; service: string; time: string } {
    return {
      status: 'ok',
      service: 'smartride-api',
      time: new Date().toISOString(),
    };
  }
}
