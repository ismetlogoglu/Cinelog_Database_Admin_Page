import fs from 'node:fs';
import path from 'node:path';

import Database from 'better-sqlite3';

function resolveDbPath() {
  // Prefer explicit path, otherwise keep it simple and local.
  return process.env.SQLITE_DB_PATH
    ? path.resolve(process.env.SQLITE_DB_PATH)
    : path.resolve(process.cwd(), 'database', 'dev.sqlite');
}

function loadSqlFile(relPath: string) {
  const fullPath = path.resolve(process.cwd(), relPath);
  return fs.readFileSync(fullPath, 'utf8');
}

let dbSingleton: Database.Database | null = null;

export function getDb() {
  if (dbSingleton) return dbSingleton;

  const dbPath = resolveDbPath();
  const isFirstRun = !fs.existsSync(dbPath);

  fs.mkdirSync(path.dirname(dbPath), { recursive: true });

  const db = new Database(dbPath);
  db.pragma('foreign_keys = ON');

  if (isFirstRun) {
    // Initialize from SQL files.
    const schemaSql = loadSqlFile('database/schema.sql');
    const seedSql = loadSqlFile('database/seed.sql');

    db.transaction(() => {
      // better-sqlite3's exec supports executing multiple statements when separated by semicolons.
      // This is far more reliable than naive splitting, especially with CTEs and multi-line SQL.
      db.exec(schemaSql);
      db.exec(seedSql);
    })();
  }

  dbSingleton = db;
  return db;
}
