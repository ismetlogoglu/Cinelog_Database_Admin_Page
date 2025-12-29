import fs from 'node:fs';
import path from 'node:path';
import Database from 'better-sqlite3';
function resolveDbPath() {
    // Prefer explicit path, otherwise keep it simple and local.
    return process.env.SQLITE_DB_PATH
        ? path.resolve(process.env.SQLITE_DB_PATH)
        : path.resolve(process.cwd(), 'database', 'dev.sqlite');
}
function loadSqlFile(relPath) {
    const fullPath = path.resolve(process.cwd(), relPath);
    return fs.readFileSync(fullPath, 'utf8');
}
function naiveSplitSqlStatements(sql) {
    // Good enough for our controlled schema/seed files.
    // Removes line comments and splits on semicolons.
    const withoutLineComments = sql.replace(/^\s*--.*$/gm, '');
    return withoutLineComments
        .split(/;\s*\n/g)
        .map((s) => s.trim())
        .filter((s) => s.length > 0);
}
let dbSingleton = null;
export function getDb() {
    if (dbSingleton)
        return dbSingleton;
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
            for (const stmt of naiveSplitSqlStatements(schemaSql))
                db.exec(stmt);
            for (const stmt of naiveSplitSqlStatements(seedSql))
                db.exec(stmt);
        })();
    }
    dbSingleton = db;
    return db;
}
