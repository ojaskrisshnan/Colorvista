const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.resolve(__dirname, '../colorvista.db');
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Error connecting to SQLite database:', err.message);
  } else {
    console.log('Connected to SQLite database at:', dbPath);
    initializeTables();
  }
});

function initializeTables() {
  db.serialize(() => {
    // Create Users table
    db.run(`
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'customer'
      )
    `);

    // Create Colors table
    db.run(`
      CREATE TABLE IF NOT EXISTS colors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        company TEXT NOT NULL,
        name TEXT NOT NULL,
        shade_code TEXT NOT NULL,
        rgb TEXT NOT NULL,
        hex TEXT NOT NULL,
        lrv INTEGER NOT NULL,
        finish_type TEXT NOT NULL,
        usage TEXT NOT NULL,
        texture TEXT NOT NULL
      )
    `);

    // Create Wallpapers table
    db.run(`
      CREATE TABLE IF NOT EXISTS wallpapers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT NOT NULL,
        name TEXT NOT NULL,
        texture_url TEXT NOT NULL,
        type TEXT NOT NULL,
        finish TEXT NOT NULL
      )
    `);

    // Create Projects table
    db.run(`
      CREATE TABLE IF NOT EXISTS projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        room_name TEXT NOT NULL,
        original_image TEXT,
        segmented_image TEXT,
        selected_paint TEXT,
        selected_wallpaper TEXT,
        dimensions TEXT,
        notes TEXT,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    `);
  });
}

module.exports = db;
