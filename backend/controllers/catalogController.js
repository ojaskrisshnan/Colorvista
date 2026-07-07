const db = require('../config/db');

exports.getColors = (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const limit = parseInt(req.query.limit) || 50;
  const offset = (page - 1) * limit;
  const company = req.query.company;
  const search = req.query.search;
  const finish = req.query.finish;

  let query = `SELECT * FROM colors WHERE 1=1`;
  const params = [];

  if (company) {
    query += ` AND company = ?`;
    params.push(company);
  }
  if (finish) {
    query += ` AND finish_type = ?`;
    params.push(finish);
  }
  if (search) {
    query += ` AND (name LIKE ? OR shade_code LIKE ? OR hex LIKE ?)`;
    const searchParam = `%${search}%`;
    params.push(searchParam, searchParam, searchParam);
  }

  // Get total count for pagination headers
  const countQuery = query.replace('SELECT * FROM colors', 'SELECT COUNT(*) as count');
  db.get(countQuery, params, (err, row) => {
    if (err) {
      return res.status(500).json({ error: err.message });
    }
    const totalCount = row ? row.count : 0;

    query += ` LIMIT ? OFFSET ?`;
    params.push(limit, offset);

    db.all(query, params, (err, rows) => {
      if (err) {
        return res.status(500).json({ error: err.message });
      }
      res.json({
        total: totalCount,
        page,
        limit,
        pages: Math.ceil(totalCount / limit),
        data: rows
      });
    });
  });
};

exports.getColorByShade = (req, res) => {
  const { shade } = req.params;
  const query = `SELECT * FROM colors WHERE shade_code = ?`;
  db.get(query, [shade], (err, color) => {
    if (err) {
      return res.status(500).json({ error: err.message });
    }
    if (!color) {
      return res.status(404).json({ error: 'Color shade not found' });
    }
    res.json(color);
  });
};

exports.getWallpapers = (req, res) => {
  const page = parseInt(req.query.page) || 1;
  const limit = parseInt(req.query.limit) || 40;
  const offset = (page - 1) * limit;
  const category = req.query.category;
  const search = req.query.search;

  let query = `SELECT * FROM wallpapers WHERE 1=1`;
  const params = [];

  if (category) {
    query += ` AND category = ?`;
    params.push(category);
  }
  if (search) {
    query += ` AND name LIKE ?`;
    params.push(`%${search}%`);
  }

  const countQuery = query.replace('SELECT * FROM wallpapers', 'SELECT COUNT(*) as count');
  db.get(countQuery, params, (err, row) => {
    if (err) {
      return res.status(500).json({ error: err.message });
    }
    const totalCount = row ? row.count : 0;

    query += ` LIMIT ? OFFSET ?`;
    params.push(limit, offset);

    db.all(query, params, (err, rows) => {
      if (err) {
        return res.status(500).json({ error: err.message });
      }
      res.json({
        total: totalCount,
        page,
        limit,
        pages: Math.ceil(totalCount / limit),
        data: rows
      });
    });
  });
};
