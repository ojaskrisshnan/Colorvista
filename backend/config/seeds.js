const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.resolve(__dirname, '../colorvista.db');
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Error connecting to SQLite database:', err.message);
    process.exit(1);
  }
  runSeeding();
});

const companies = [
  'Asian Paints', 'Berger Paints', 'Dulux', 'Nerolac', 'Indigo Paints', 
  'Nippon Paint', 'Sherwin-Williams', 'Benjamin Moore', 'Behr', 'Jotun'
];

const colorBases = [
  { name: 'Red', hexes: ['#E74C3C', '#C0392B', '#E57373', '#EF5350', '#F44336', '#D32F2F', '#B71C1C', '#FF8A80', '#FF5252', '#FF1744'] },
  { name: 'Blue', hexes: ['#3498DB', '#2980B9', '#64B5F6', '#42A5F5', '#2196F3', '#1976D2', '#0D47A1', '#82B1FF', '#448AFF', '#2979FF'] },
  { name: 'Green', hexes: ['#2ECC71', '#27AE60', '#81C784', '#66BB6A', '#4CAF50', '#388E3C', '#1B5E20', '#B9F6CA', '#69F0AE', '#00E676'] },
  { name: 'Yellow', hexes: ['#F1C40F', '#F39C12', '#FFF176', '#FFEE58', '#FFEB3B', '#FBC02D', '#F57F17', '#FFE57F', '#FFD740', '#FFC400'] },
  { name: 'Grey', hexes: ['#BDC3C7', '#95A5A6', '#7F8C8D', '#EEEEEE', '#E0E0E0', '#BDBDBD', '#9E9E9E', '#757575', '#616161', '#424242'] },
  { name: 'Teal', hexes: ['#1ABC9C', '#16A085', '#4DB6AC', '#26A69A', '#009688', '#00796B', '#004D40', '#A7FFEB', '#64FFDA', '#1DE9B6'] },
  { name: 'Purple', hexes: ['#9B59B6', '#8E44AD', '#BA68C8', '#AB47BC', '#9C27B0', '#7B1FA2', '#4A148C', '#E040FB', '#D500F9', '#AA00FF'] },
  { name: 'Orange', hexes: ['#E67E22', '#D35400', '#FFB74D', '#FFA726', '#FF9800', '#F57C00', '#E65100', '#FFD180', '#FFAB40', '#FF9100'] },
  { name: 'Pink', hexes: ['#F5B041', '#EB984E', '#F8BBD0', '#F48FB1', '#F06292', '#EC407A', '#E91E63', '#D81B60', '#C2185B', '#880E4F'] },
  { name: 'Beige', hexes: ['#F5F5DC', '#FDF5E6', '#FAF0E6', '#FFF8DC', '#FFEBCD', '#FFE4C4', '#FFDEAD', '#F5DEB3', '#DEB887', '#D2B48C'] }
];

const finishes = ['Matte', 'Gloss', 'Satin', 'Luxury Emulsion', 'Metallic', 'Textured Paint', 'Pearl Finish', 'Velvet Finish', 'Cement Finish', 'Stone Finish'];
const usages = ['Interior', 'Exterior', 'Both'];
const textures = ['Smooth', 'Fine Grain', 'Heavy Sand', 'Metallic Leaf', 'Pearl Stucco', 'Velvet Smooth', 'Rough Cement', 'Coarse Stone'];

const wallpaperCategories = [
  'Modern', 'Luxury', 'Wood', 'Marble', 'Concrete', 'Minimal', 'Scandinavian', 'Kids', 
  'Luxury Hotel', 'Vintage', 'Brick', 'Stone', 'Geometric', 'Floral', 'Industrial', 
  '3D Wallpapers', 'Fabric', 'Metallic', 'Matte', 'Gloss'
];

function runSeeding() {
  db.serialize(() => {
    console.log('Ensuring tables are initialized...');
    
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

    console.log('Clearing old entries...');
    db.run('DELETE FROM colors');
    db.run('DELETE FROM wallpapers');

    console.log('Inserting 1000 paint colors...');
    const colorStmt = db.prepare(`
      INSERT INTO colors (company, name, shade_code, rgb, hex, lrv, finish_type, usage, texture)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);

    for (let i = 0; i < 1000; i++) {
      const company = companies[i % companies.length];
      const base = colorBases[i % colorBases.length];
      const hex = base.hexes[Math.floor(i / colorBases.length) % base.hexes.length];
      
      const cleanHex = hex.replace('#', '');
      const r = parseInt(cleanHex.substring(0, 2), 16);
      const g = parseInt(cleanHex.substring(2, 4), 16);
      const b = parseInt(cleanHex.substring(4, 6), 16);
      const rgb = `${r},${g},${b}`;
      
      const shade_code = `${company.substring(0, 2).toUpperCase()}-${1000 + i}`;
      const name = `${base.name} Premium Shade ${i + 1}`;
      const lrv = 10 + (i % 81);
      const finish = finishes[i % finishes.length];
      const usage = usages[i % usages.length];
      const texture = textures[i % textures.length];

      colorStmt.run(company, name, shade_code, rgb, hex, lrv, finish, usage, texture);
    }
    colorStmt.finalize();
    console.log('Seeded 1000 paint colors.');

    console.log('Inserting 500 wallpaper textures...');
    const wpStmt = db.prepare(`
      INSERT INTO wallpapers (category, name, texture_url, type, finish)
      VALUES (?, ?, ?, ?, ?)
    `);

    for (let i = 0; i < 500; i++) {
      const category = wallpaperCategories[i % wallpaperCategories.length];
      const name = `${category} Elegance Wallpaper ${i + 1}`;
      const texture_url = `assets/wallpapers/${category.toLowerCase()}_${i + 1}.jpg`;
      const type = i % 2 === 0 ? 'Vinyl' : 'Non-woven';
      const finish = i % 3 === 0 ? 'Matte' : (i % 3 === 1 ? 'Glossy' : 'Textured');

      wpStmt.run(category, name, texture_url, type, finish);
    }
    wpStmt.finalize();
    console.log('Seeded 500 wallpapers.');

    db.close((err) => {
      if (err) {
        console.error('Error closing database:', err.message);
      } else {
        console.log('Database seeding successfully finished.');
      }
    });
  });
}
