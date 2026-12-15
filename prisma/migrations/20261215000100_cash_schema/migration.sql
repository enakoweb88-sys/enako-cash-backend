-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "cash";

-- CreateEnum
CREATE TYPE "cash"."CashCollectionStatus" AS ENUM ('COMPLETE', 'PENDING', 'CANCELLED');

-- CreateEnum
CREATE TYPE "cash"."TransactionStatus" AS ENUM ('PENDING', 'SETTLED', 'FLAGGED', 'FAILED');

-- CreateTable
CREATE TABLE "cash"."cash_clients" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "region" TEXT NOT NULL DEFAULT 'Cameroon',
    "phone" TEXT,
    "email" TEXT,
    "outstandingBalance" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "lastVisit" TEXT NOT NULL DEFAULT 'Never',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cash_clients_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_collections" (
    "id" TEXT NOT NULL,
    "collectorId" TEXT,
    "cashUserId" TEXT,
    "clientName" TEXT NOT NULL,
    "location" TEXT NOT NULL,
    "amountCollected" DECIMAL(14,2) NOT NULL,
    "outstandingBalance" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "currency" TEXT NOT NULL DEFAULT 'XAF',
    "collectionTime" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status" "cash"."CashCollectionStatus" NOT NULL DEFAULT 'PENDING',
    "description" TEXT NOT NULL,
    "receiptUrl" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cash_collections_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_users" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "fullName" TEXT NOT NULL,
    "phone" TEXT,
    "passwordHash" TEXT NOT NULL,
    "passwordChangedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status" TEXT NOT NULL DEFAULT 'ACTIVE',
    "branch" TEXT NOT NULL DEFAULT '',
    "terminalId" TEXT NOT NULL,
    "jobLabel" TEXT NOT NULL DEFAULT 'Cash Collector',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cash_users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_otp_challenges" (
    "id" TEXT NOT NULL,
    "cashUserId" TEXT NOT NULL,
    "codeHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "attempts" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cash_otp_challenges_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_sessions" (
    "id" TEXT NOT NULL,
    "cashUserId" TEXT NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "expiresAt" TIMESTAMP(3) NOT NULL,
    "revokedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cash_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_audit_logs" (
    "id" TEXT NOT NULL,
    "actorId" TEXT,
    "action" TEXT NOT NULL,
    "entity" TEXT NOT NULL,
    "entityId" TEXT,
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cash_audit_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_transactions" (
    "id" TEXT NOT NULL,
    "reference" TEXT NOT NULL,
    "entity" TEXT NOT NULL,
    "amount" DECIMAL(14,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'XAF',
    "amountInXaf" DECIMAL(14,2),
    "exchangeRate" DECIMAL(14,4),
    "type" TEXT NOT NULL,
    "status" "cash"."TransactionStatus" NOT NULL DEFAULT 'PENDING',
    "proofUrl" TEXT,
    "settledAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "description" TEXT,
    "channel" TEXT,
    "charges" DECIMAL(14,2) DEFAULT 0,
    "idempotencyKey" TEXT,
    "requestHash" TEXT,
    "ledgerAppliedAt" TIMESTAMP(3),

    CONSTRAINT "cash_transactions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_float_accounts" (
    "id" TEXT NOT NULL,
    "channel" TEXT NOT NULL,
    "balance" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "totalIn" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "totalOut" DECIMAL(14,2) NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cash_float_accounts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_exchange_rates" (
    "id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "flag" TEXT NOT NULL DEFAULT '',
    "buyingRate" TEXT NOT NULL DEFAULT '',
    "sellingRate" TEXT NOT NULL DEFAULT '',
    "change24h" DOUBLE PRECISION NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cash_exchange_rates_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_documents" (
    "id" TEXT NOT NULL,
    "ownerId" TEXT,
    "scope" TEXT NOT NULL,
    "parentId" TEXT,
    "fileName" TEXT NOT NULL,
    "mimeType" TEXT NOT NULL,
    "size" INTEGER NOT NULL,
    "sha256" TEXT NOT NULL,
    "data" BYTEA NOT NULL,
    "scanStatus" TEXT NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3),

    CONSTRAINT "cash_documents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_otc_trades" (
    "id" TEXT NOT NULL,
    "reference" TEXT NOT NULL,
    "tradeDate" TIMESTAMP(3) NOT NULL,
    "tradeType" TEXT NOT NULL,
    "counterparty" TEXT NOT NULL,
    "asset" TEXT NOT NULL,
    "volume" DECIMAL(24,8) NOT NULL,
    "rateXaf" DECIMAL(20,4) NOT NULL,
    "totalXaf" DECIMAL(22,2) NOT NULL,
    "notes" TEXT,
    "verificationStatus" TEXT NOT NULL DEFAULT 'UNVERIFIED',
    "verifiedById" TEXT,
    "verifiedAt" TIMESTAMP(3),
    "createdById" TEXT NOT NULL,
    "voidedAt" TIMESTAMP(3),
    "voidedById" TEXT,
    "voidReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cash_otc_trades_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_otc_payments" (
    "id" TEXT NOT NULL,
    "reference" TEXT NOT NULL,
    "tradeId" TEXT NOT NULL,
    "direction" TEXT NOT NULL,
    "amountXaf" DECIMAL(22,2) NOT NULL,
    "method" TEXT NOT NULL,
    "transactionReference" TEXT,
    "receiptDocumentId" TEXT,
    "paidAt" TIMESTAMP(3) NOT NULL,
    "createdById" TEXT NOT NULL,
    "verificationStatus" TEXT NOT NULL DEFAULT 'UNVERIFIED',
    "verifiedById" TEXT,
    "verifiedAt" TIMESTAMP(3),
    "voidedAt" TIMESTAMP(3),
    "voidedById" TEXT,
    "voidReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cash_otc_payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_otc_audit_events" (
    "id" TEXT NOT NULL,
    "actorId" TEXT NOT NULL,
    "action" TEXT NOT NULL,
    "entity" TEXT NOT NULL,
    "entityId" TEXT NOT NULL,
    "before" JSONB,
    "after" JSONB,
    "reason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cash_otc_audit_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_otc_daily_closes" (
    "id" TEXT NOT NULL,
    "businessDate" DATE NOT NULL,
    "totals" JSONB NOT NULL,
    "closedById" TEXT NOT NULL,
    "closedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cash_otc_daily_closes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "cash"."cash_kyc_submissions" (
    "id" TEXT NOT NULL,
    "applicantType" TEXT NOT NULL,
    "applicantName" TEXT NOT NULL,
    "email" TEXT,
    "phone" TEXT,
    "payload" JSONB NOT NULL,
    "documents" JSONB NOT NULL,
    "status" TEXT NOT NULL DEFAULT 'PENDING',
    "rejectionReason" TEXT,
    "reviewedById" TEXT,
    "reviewedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cash_kyc_submissions_pkey" PRIMARY KEY ("id")
);

-- The database owner is reserved for one-time migrations. The API connects as
-- cash_runtime and is the only role permitted to access these non-public tables.
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'cash_runtime') THEN
    RAISE EXCEPTION 'Create the restricted cash_runtime role before applying Cash migrations';
  END IF;
END $$;

REVOKE ALL ON SCHEMA "cash" FROM PUBLIC, anon, authenticated, service_role;
GRANT USAGE ON SCHEMA "cash" TO cash_runtime;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA "cash" TO cash_runtime;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA "cash" TO cash_runtime;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA "cash" GRANT ALL PRIVILEGES ON TABLES TO cash_runtime;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA "cash" GRANT USAGE, SELECT ON SEQUENCES TO cash_runtime;

DO $$
DECLARE table_name text;
BEGIN
  FOREACH table_name IN ARRAY ARRAY[
    'cash_clients', 'cash_collections', 'cash_users', 'cash_otp_challenges',
    'cash_sessions', 'cash_audit_logs', 'cash_transactions', 'cash_float_accounts',
    'cash_exchange_rates', 'cash_documents', 'cash_otc_trades', 'cash_otc_payments',
    'cash_otc_audit_events', 'cash_otc_daily_closes', 'cash_kyc_submissions'
  ] LOOP
    EXECUTE format('ALTER TABLE cash.%I ENABLE ROW LEVEL SECURITY', table_name);
    EXECUTE format('CREATE POLICY cash_runtime_access ON cash.%I TO cash_runtime USING (true) WITH CHECK (true)', table_name);
  END LOOP;
END $$;

-- CreateIndex
CREATE INDEX "cash_clients_name_idx" ON "cash"."cash_clients"("name");

-- CreateIndex
CREATE INDEX "cash_clients_phone_idx" ON "cash"."cash_clients"("phone");

-- CreateIndex
CREATE INDEX "cash_clients_email_idx" ON "cash"."cash_clients"("email");

-- CreateIndex
CREATE INDEX "cash_collections_cashUserId_idx" ON "cash"."cash_collections"("cashUserId");

-- CreateIndex
CREATE INDEX "cash_collections_collectorId_idx" ON "cash"."cash_collections"("collectorId");

-- CreateIndex
CREATE INDEX "cash_collections_status_idx" ON "cash"."cash_collections"("status");

-- CreateIndex
CREATE INDEX "cash_collections_collectionTime_idx" ON "cash"."cash_collections"("collectionTime");

-- CreateIndex
CREATE UNIQUE INDEX "cash_users_email_key" ON "cash"."cash_users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "cash_users_terminalId_key" ON "cash"."cash_users"("terminalId");

-- CreateIndex
CREATE INDEX "cash_otp_challenges_cashUserId_expiresAt_idx" ON "cash"."cash_otp_challenges"("cashUserId", "expiresAt");

-- CreateIndex
CREATE INDEX "cash_sessions_cashUserId_revokedAt_idx" ON "cash"."cash_sessions"("cashUserId", "revokedAt");

-- CreateIndex
CREATE INDEX "cash_audit_logs_actorId_createdAt_idx" ON "cash"."cash_audit_logs"("actorId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "cash_transactions_reference_key" ON "cash"."cash_transactions"("reference");

-- CreateIndex
CREATE UNIQUE INDEX "cash_transactions_idempotencyKey_key" ON "cash"."cash_transactions"("idempotencyKey");

-- CreateIndex
CREATE INDEX "cash_transactions_status_idx" ON "cash"."cash_transactions"("status");

-- CreateIndex
CREATE INDEX "cash_transactions_createdAt_idx" ON "cash"."cash_transactions"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "cash_float_accounts_channel_key" ON "cash"."cash_float_accounts"("channel");

-- CreateIndex
CREATE UNIQUE INDEX "cash_exchange_rates_code_key" ON "cash"."cash_exchange_rates"("code");

-- CreateIndex
CREATE INDEX "cash_documents_ownerId_scope_idx" ON "cash"."cash_documents"("ownerId", "scope");

-- CreateIndex
CREATE INDEX "cash_documents_scope_parentId_idx" ON "cash"."cash_documents"("scope", "parentId");

-- CreateIndex
CREATE INDEX "cash_documents_expiresAt_idx" ON "cash"."cash_documents"("expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "cash_otc_trades_reference_key" ON "cash"."cash_otc_trades"("reference");

-- CreateIndex
CREATE INDEX "cash_otc_trades_tradeDate_voidedAt_idx" ON "cash"."cash_otc_trades"("tradeDate", "voidedAt");

-- CreateIndex
CREATE INDEX "cash_otc_trades_createdById_tradeDate_idx" ON "cash"."cash_otc_trades"("createdById", "tradeDate");

-- CreateIndex
CREATE UNIQUE INDEX "cash_otc_payments_reference_key" ON "cash"."cash_otc_payments"("reference");

-- CreateIndex
CREATE UNIQUE INDEX "cash_otc_payments_receiptDocumentId_key" ON "cash"."cash_otc_payments"("receiptDocumentId");

-- CreateIndex
CREATE INDEX "cash_otc_payments_tradeId_paidAt_idx" ON "cash"."cash_otc_payments"("tradeId", "paidAt");

-- CreateIndex
CREATE INDEX "cash_otc_payments_paidAt_voidedAt_idx" ON "cash"."cash_otc_payments"("paidAt", "voidedAt");

-- CreateIndex
CREATE INDEX "cash_otc_audit_events_entity_entityId_createdAt_idx" ON "cash"."cash_otc_audit_events"("entity", "entityId", "createdAt");

-- CreateIndex
CREATE INDEX "cash_otc_audit_events_actorId_createdAt_idx" ON "cash"."cash_otc_audit_events"("actorId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "cash_otc_daily_closes_businessDate_key" ON "cash"."cash_otc_daily_closes"("businessDate");

-- CreateIndex
CREATE INDEX "cash_otc_daily_closes_closedAt_idx" ON "cash"."cash_otc_daily_closes"("closedAt");

-- CreateIndex
CREATE INDEX "cash_kyc_submissions_status_idx" ON "cash"."cash_kyc_submissions"("status");

-- AddForeignKey
ALTER TABLE "cash"."cash_collections" ADD CONSTRAINT "cash_collections_cashUserId_fkey" FOREIGN KEY ("cashUserId") REFERENCES "cash"."cash_users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_otp_challenges" ADD CONSTRAINT "cash_otp_challenges_cashUserId_fkey" FOREIGN KEY ("cashUserId") REFERENCES "cash"."cash_users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_sessions" ADD CONSTRAINT "cash_sessions_cashUserId_fkey" FOREIGN KEY ("cashUserId") REFERENCES "cash"."cash_users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_otc_trades" ADD CONSTRAINT "cash_otc_trades_verifiedById_fkey" FOREIGN KEY ("verifiedById") REFERENCES "cash"."cash_users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_otc_trades" ADD CONSTRAINT "cash_otc_trades_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "cash"."cash_users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_otc_payments" ADD CONSTRAINT "cash_otc_payments_tradeId_fkey" FOREIGN KEY ("tradeId") REFERENCES "cash"."cash_otc_trades"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_otc_payments" ADD CONSTRAINT "cash_otc_payments_receiptDocumentId_fkey" FOREIGN KEY ("receiptDocumentId") REFERENCES "cash"."cash_documents"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_otc_payments" ADD CONSTRAINT "cash_otc_payments_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES "cash"."cash_users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_otc_payments" ADD CONSTRAINT "cash_otc_payments_verifiedById_fkey" FOREIGN KEY ("verifiedById") REFERENCES "cash"."cash_users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_otc_audit_events" ADD CONSTRAINT "cash_otc_audit_events_actorId_fkey" FOREIGN KEY ("actorId") REFERENCES "cash"."cash_users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cash"."cash_otc_daily_closes" ADD CONSTRAINT "cash_otc_daily_closes_closedById_fkey" FOREIGN KEY ("closedById") REFERENCES "cash"."cash_users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
