# ENAKO Cash API

Independent API and PostgreSQL schema for the ENAKO Cash site. All Cash workflows use the private `cash` schema in Supabase project `ltdodqloxdpnsvthkowl`; the API has no ENAKO OS database models or credentials.

## Local setup

1. Install Node.js 20 or later and copy `.env.example` to `.env`.
2. Create a restricted `cash_runtime` login role in the Cash Supabase project and give it a unique password. Keep that password in your password manager and provider dashboards; do not commit or send it in chat.
3. Download the root CA certificate for this Supabase project from its Database settings and replace `config/supabase-ca.crt` with that file. Set `DATABASE_URL` to the Supabase session pooler URL for `cash_runtime` and `DIRECT_URL` to the session pooler URL for the migration owner, both with `schema=cash`, `sslmode=verify-full`, and `sslrootcert` pointing to the certificate file. Session mode supports persistent Render services and avoids IPv6-only direct-connection reachability issues.
4. Set `CASH_JWT_SECRET` to a randomly generated secret of at least 32 bytes. Copy `CASH_ACCESS_GRANTS` from the Cash account IDs and role grants after the records have been migrated.
5. Configure Cloudflare Access issuer and Cash application audience values. Use `GATEWAY_ACCESS_MODE=local-only` for local loopback development only.
6. Run `npm ci`, `npm run prisma:deploy`, and `npm run build`; then `npm start`.

### Restricted database role

In the Cash project's Supabase SQL Editor, create the runtime role using a strong password generated locally. Replace the password placeholder locally and execute this statement without saving it in the repository:

```sql
CREATE ROLE cash_runtime LOGIN PASSWORD '<GENERATE-AND-KEEP-PRIVATE>'
  NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOBYPASSRLS;
```

Prisma migrations run separately with the direct migration-owner connection. They grant this runtime role access to Cash tables only and enable row-level security with an API-only policy. The `cash` schema is separate from Supabase's exposed `public` schema.

## Render deployment

The repository-root `render.yaml` defines the `enako-cash-api` Docker web service, health check, database migration pre-deploy command, and required environment variable names. Connect the GitHub repository `enakoweb88-sys/enako-cash-backend` to Render and apply its Blueprint. Add the restricted runtime pooler URL to `DATABASE_URL` and the privileged migration pooler URL to `DIRECT_URL` in Render's Environment page; neither belongs in Git. Add the Cloudflare Access team domain and Cash audience there as well. Render generates the Cash JWT secret.

The API uses a private local ClamAV scanner for uploaded Cash documents, so the Blueprint selects Render's 2 GB `1c-2g` compute plan. Render describes that plan as 1 CPU and 2 GB RAM; verify current plan pricing in your Render dashboard before applying the Blueprint.

## Data migration and cutover

Pause Cash writes during the copy. Set `CASH_SOURCE_DATABASE_URL` to the current backend's read connection and `CASH_SOURCE_SUPABASE_PROJECT_REF` to the current database project reference in your local shell; never add either connection string to Git. Apply the new schema first, then run `npm run migrate:data -- --confirm-cash-data-copy`. This copies Cash accounts and business records while preserving account IDs, verifies row counts in one target transaction, and intentionally omits OTP challenges and active sessions so users sign in again. Then configure matching role grants, validate representative OTC payments/documents/reconciliation records, and change the Cash Cloudflare Access proxy's backend origin to the new Render service. The previous API remains available until that cutover is confirmed.

## API route compatibility

The backend keeps the current `/api/v1/cash-*` routes, including Cash login, OTC trades/payments, collections, financial transactions, Cash KYC, receipts, and exchange rates. This lets the frontend switch its API base URL without a route rewrite.
