import postgres from "postgres";

let client;
export function getDb() {
  if (!process.env.DATABASE_URL) {
    throw Object.assign(new Error("Neon DATABASE_URL is not configured"), { status: 503 });
  }
  if (!client) {
    client = postgres(process.env.DATABASE_URL, {
      max: Number(process.env.DATABASE_POOL_MAX || 5),
      idle_timeout: 20,
      connect_timeout: 10,
      ssl: "require",
      prepare: false
    });
  }
  return client;
}
export async function dbQuery(strings, ...values) {
  return getDb()(strings, ...values);
}
