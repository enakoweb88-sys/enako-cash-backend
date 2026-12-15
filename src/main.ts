import { ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { NestFactory } from '@nestjs/core';
import { NestExpressApplication } from '@nestjs/platform-express';
import { json, urlencoded } from 'express';
import cookieParser from 'cookie-parser';
import helmet from 'helmet';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create<NestExpressApplication>(AppModule, { abortOnError: false });
  const config = app.get(ConfigService);
  app.setGlobalPrefix('api/v1');
  app.set('trust proxy', 1);
  app.use((_request: any, response: any, next: () => void) => { response.setHeader('Cache-Control', 'private, no-store'); next(); });
  app.use(json({ limit: '2mb' }));
  app.use(urlencoded({ limit: '128kb', extended: false }));
  app.use(helmet({ crossOriginResourcePolicy: { policy: 'cross-origin' } }));
  app.use(cookieParser());

  const origins = (config.get<string>('CORS_ORIGIN') || '').split(',').map((item) => item.trim()).filter(Boolean);
  for (const origin of origins) {
    let parsed: URL;
    try { parsed = new URL(origin); } catch { throw new Error('CORS_ORIGIN must contain comma-separated origins'); }
    if (!['https:', 'http:'].includes(parsed.protocol) || parsed.origin !== origin) throw new Error('CORS_ORIGIN values must be exact origins without paths');
  }
  app.enableCors({ origin: origins, credentials: false, methods: ['GET', 'POST', 'PATCH', 'PUT', 'DELETE', 'OPTIONS'], allowedHeaders: ['Content-Type', 'Authorization', 'Idempotency-Key', 'Cf-Access-Jwt-Assertion'] });
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: false, transform: true, transformOptions: { enableImplicitConversion: true } }));

  const port = Number(config.get<string>('PORT') || 10000);
  await app.listen(port, '0.0.0.0');
}

bootstrap().catch(() => {
  console.error('Cash backend startup failed; inspect the private deployment logs.');
  process.exit(1);
});
