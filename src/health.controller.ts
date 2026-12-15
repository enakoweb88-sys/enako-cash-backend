import { Controller, Get } from '@nestjs/common';
import { PublicApi } from './common/gateway-access';
import { PrismaService } from './modules/prisma/prisma.service';

@Controller('health')
export class HealthController {
  constructor(private readonly prisma: PrismaService) {}

  @Get()
  @PublicApi()
  async health() {
    await this.prisma.$queryRaw`SELECT 1 FROM cash.cash_users LIMIT 0`;
    return { status: 'ok', service: 'enako-cash-api' };
  }
}
