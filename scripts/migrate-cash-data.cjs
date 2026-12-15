const { Pool } = require('pg');

const tables = [
  'cash_users', 'cash_clients', 'cash_audit_logs', 'cash_collections',
  'cash_transactions', 'cash_float_accounts', 'cash_exchange_rates', 'cash_documents',
  'cash_otc_trades', 'cash_otc_payments', 'cash_otc_audit_events',
  'cash_otc_daily_closes', 'cash_kyc_submissions',
];

function quote(identifier) {
  if (!/^[a-z_][a-z0-9_]*$/.test(identifier)) throw new Error('Unexpected database identifier');
  return `"${identifier}"`;
}

async function columns(client, schema, table) {
  const result = await client.query(
    'SELECT column_name FROM information_schema.columns WHERE table_schema = $1 AND table_name = $2 ORDER BY ordinal_position',
    [schema, table],
  );
  return result.rows.map((row) => row.column_name);
}

async function count(client, schema, table) {
  const result = await client.query(`SELECT count(*)::bigint AS count FROM ${quote(schema)}.${quote(table)}`);
  return Number(result.rows[0].count);
}

async function migrate() {
  if (process.argv[2] !== '--confirm-cash-data-copy') throw new Error('Pass --confirm-cash-data-copy to start the one-way Cash data copy');
  const sourceUrl = process.env.CASH_SOURCE_DATABASE_URL;
  const targetUrl = process.env.DATABASE_URL;
  const sourceRef = process.env.CASH_SOURCE_SUPABASE_PROJECT_REF;
  const targetRef = process.env.SUPABASE_DB_PROJECT_REF;
  if (!sourceUrl || !targetUrl || !sourceRef || !targetRef) throw new Error('Set source and target Cash database URLs and Supabase project references in the local process environment');
  const sourceConnection = new URL(sourceUrl);
  const targetConnection = new URL(targetUrl);
  if (!/^[a-z0-9]{20}$/.test(sourceRef) || !/^[a-z0-9]{20}$/.test(targetRef) || sourceRef === targetRef
    || (!sourceConnection.hostname.includes(sourceRef) && !sourceConnection.username.endsWith('.' + sourceRef))
    || (!targetConnection.hostname.includes(targetRef) && !targetConnection.username.endsWith('.' + targetRef))) {
    throw new Error('Source and target references must identify two distinct Supabase projects');
  }

  const source = new Pool({ connectionString: sourceUrl, max: 1 });
  const target = new Pool({ connectionString: targetUrl, max: 1 });
  const sourceClient = await source.connect();
  const targetClient = await target.connect();
  let targetTransaction = false;
  try {
    await sourceClient.query('BEGIN ISOLATION LEVEL REPEATABLE READ READ ONLY');
    const sourceCounts = new Map();
    for (const table of tables) sourceCounts.set(table, await count(sourceClient, 'public', table));

    await targetClient.query('BEGIN');
    targetTransaction = true;
    for (const table of tables) {
      if (await count(targetClient, 'cash', table) !== 0) throw new Error(`Target table ${table} is not empty; stopping without changing target data`);
    }

    for (const table of tables) {
      const sourceColumns = await columns(sourceClient, 'public', table);
      const targetColumns = await columns(targetClient, 'cash', table);
      if (!sourceColumns.length || sourceColumns.length !== targetColumns.length || sourceColumns.some((column) => !targetColumns.includes(column))) {
        throw new Error(`Source and target columns do not match for ${table}`);
      }
      const names = targetColumns.map(quote).join(', ');
      const placeholders = targetColumns.map((_, index) => `$${index + 1}`).join(', ');
      const batchSize = table === 'cash_documents' ? 2 : 100;
      let lastId = '';
      let copied = 0;
      while (true) {
        const batch = await sourceClient.query(`SELECT * FROM public.${quote(table)} WHERE id > $1 ORDER BY id LIMIT $2`, [lastId, batchSize]);
        if (!batch.rows.length) break;
        for (const row of batch.rows) {
          await targetClient.query(`INSERT INTO cash.${quote(table)} (${names}) VALUES (${placeholders})`, targetColumns.map((column) => row[column]));
        }
        copied += batch.rows.length;
        lastId = batch.rows[batch.rows.length - 1].id;
      }
      if (copied !== sourceCounts.get(table)) throw new Error(`Source row count changed for ${table}; aborting migration`);
      console.log(`${table}: ${copied} rows copied`);
    }

    for (const table of tables) {
      if (await count(targetClient, 'cash', table) !== sourceCounts.get(table)) throw new Error(`Target row count mismatch for ${table}`);
    }
    await targetClient.query('COMMIT');
    targetTransaction = false;
    await sourceClient.query('COMMIT');
    console.log('Cash data copy completed. Active sessions and OTP challenges were intentionally excluded.');
  } catch (error) {
    if (targetTransaction) await targetClient.query('ROLLBACK').catch(() => {});
    await sourceClient.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    sourceClient.release();
    targetClient.release();
    await Promise.all([source.end(), target.end()]);
  }
}

migrate().catch((error) => {
  console.error(`Cash data copy failed: ${error.message}`);
  process.exitCode = 1;
});
