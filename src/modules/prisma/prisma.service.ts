import { INestApplication, Injectable, OnModuleInit } from '@nestjs/common';
import { X509Certificate } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { PrismaClient } from '../../generated/cash-client';

const certificatePath = resolve(process.cwd(), 'config/supabase-ca.crt');

@Injectable()
export class PrismaService extends PrismaClient implements OnModuleInit {
  constructor() {
    const url = process.env.DATABASE_URL;
    if (url) {
      const parsed = new URL(url);
      const ref = process.env.SUPABASE_DB_PROJECT_REF;
      if (!ref || !/^[a-z0-9]{20}$/.test(ref) || parsed.protocol !== 'postgresql:' || (!parsed.hostname.includes(ref) && !parsed.username.endsWith('.' + ref))
        || parsed.searchParams.get('sslmode') !== 'verify-full' || parsed.searchParams.get('sslrootcert') !== certificatePath) {
        throw new Error('Cash DATABASE_URL must point to the configured Cash Supabase project');
      }
      const certificate = new X509Certificate(readFileSync(certificatePath));
      if (!certificate.ca || Date.now() < Date.parse(certificate.validFrom) || Date.now() > Date.parse(certificate.validTo)) {
        throw new Error('Cash Supabase database trust certificate is unavailable or invalid');
      }
    }
    super(url ? { datasources: { db: { url } } } : undefined);
  }

  async onModuleInit() {
    await this.$connect();
    if (process.env.NODE_ENV === 'production') {
      const roles = await this.$queryRaw<Array<{ name: string; unsafe: boolean }>>`
        SELECT current_user AS name, (rolsuper OR rolbypassrls OR rolcreatedb OR rolcreaterole
          OR has_schema_privilege(current_user, 'cash', 'CREATE')
          OR EXISTS (SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
            WHERE n.nspname = 'cash' AND pg_has_role(current_user, c.relowner, 'MEMBER'))) AS unsafe
        FROM pg_roles WHERE rolname = current_user`;
      if (roles[0]?.name !== 'cash_runtime' || roles[0].unsafe) throw new Error('Cash API requires the separately provisioned, non-owner cash_runtime database role');
    }
  }
  async enableShutdownHooks(app: INestApplication) { process.on('beforeExit', async () => app.close()); }
}
