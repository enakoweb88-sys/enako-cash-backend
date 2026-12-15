import { APP_GUARD } from '@nestjs/core';
import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { JwtModule } from '@nestjs/jwt';
import { ThrottlerGuard, ThrottlerModule } from '@nestjs/throttler';
import { CashCollectionsModule } from './modules/cash-collections/cash-collections.module';
import { PrismaModule } from './modules/prisma/prisma.module';
import { CashGatewayAccess, CashGatewayGuard } from './common/gateway-access';
import { HealthController } from './health.controller';

@Module({
  imports: [ConfigModule.forRoot({ isGlobal: true }), JwtModule.register({}), ThrottlerModule.forRoot([{ ttl: 60_000, limit: 120 }]), PrismaModule, CashCollectionsModule],
  controllers: [HealthController],
  providers: [CashGatewayAccess, { provide: APP_GUARD, useClass: CashGatewayGuard }, { provide: APP_GUARD, useClass: ThrottlerGuard }],
})
export class AppModule {}
