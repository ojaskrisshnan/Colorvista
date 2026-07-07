const db = require('../config/db');

exports.createProject = (req, res) => {
  const { room_name, selected_paint, selected_wallpaper, dimensions, notes } = req.body;
  const user_id = req.user.id; // From auth middleware

  if (!room_name) {
    return res.status(400).json({ error: 'Room name is required' });
  }

  // Handle uploaded images if any
  const original_image = req.files && req.files['original_image'] ? `uploads/${req.files['original_image'][0].filename}` : null;
  const segmented_image = req.files && req.files['segmented_image'] ? `uploads/${req.files['segmented_image'][0].filename}` : null;

  const query = `
    INSERT INTO projects (user_id, room_name, original_image, segmented_image, selected_paint, selected_wallpaper, dimensions, notes)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
  `;
  const params = [
    user_id,
    room_name,
    original_image,
    segmented_image,
    selected_paint ? JSON.stringify(selected_paint) : null,
    selected_wallpaper ? JSON.stringify(selected_wallpaper) : null,
    dimensions ? JSON.stringify(dimensions) : null,
    notes || ''
  ];

  db.run(query, params, function(err) {
    if (err) {
      return res.status(500).json({ error: err.message });
    }
    res.status(201).json({
      message: 'Project created successfully',
      projectId: this.lastID,
      project: {
        id: this.lastID,
        user_id,
        room_name,
        original_image,
        segmented_image,
        selected_paint,
        selected_wallpaper,
        dimensions,
        notes
      }
    });
  });
};

exports.getProjects = (req, res) => {
  const user_id = req.user.id;
  const query = `SELECT * FROM projects WHERE user_id = ? ORDER BY created_at DESC`;
  db.all(query, [user_id], (err, rows) => {
    if (err) {
      return res.status(500).json({ error: err.message });
    }
    // Parse JSON strings
    const projects = rows.map(project => ({
      ...project,
      selected_paint: project.selected_paint ? JSON.parse(project.selected_paint) : null,
      selected_wallpaper: project.selected_wallpaper ? JSON.parse(project.selected_wallpaper) : null,
      dimensions: project.dimensions ? JSON.parse(project.dimensions) : null
    }));
    res.json(projects);
  });
};

exports.getProjectById = (req, res) => {
  const { id } = req.params;
  const user_id = req.user.id;

  const query = `SELECT * FROM projects WHERE id = ? AND user_id = ?`;
  db.get(query, [id, user_id], (err, project) => {
    if (err) {
      return res.status(500).json({ error: err.message });
    }
    if (!project) {
      return res.status(404).json({ error: 'Project not found' });
    }
    
    res.json({
      ...project,
      selected_paint: project.selected_paint ? JSON.parse(project.selected_paint) : null,
      selected_wallpaper: project.selected_wallpaper ? JSON.parse(project.selected_wallpaper) : null,
      dimensions: project.dimensions ? JSON.parse(project.dimensions) : null
    });
  });
};

exports.deleteProject = (req, res) => {
  const { id } = req.params;
  const user_id = req.user.id;

  const query = `DELETE FROM projects WHERE id = ? AND user_id = ?`;
  db.run(query, [id, user_id], function(err) {
    if (err) {
      return res.status(500).json({ error: err.message });
    }
    if (this.changes === 0) {
      return res.status(404).json({ error: 'Project not found or unauthorized' });
    }
    res.json({ message: 'Project deleted successfully' });
  });
};
