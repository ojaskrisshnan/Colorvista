const express = require('express');
const cors = require('cors');
const path = require('path');
const fs = require('fs');
const jwt = require('jsonwebtoken');
const multer = require('multer');

// Controllers
const authController = require('./controllers/authController');
const catalogController = require('./controllers/catalogController');
const projectController = require('./controllers/projectController');
const aiController = require('./controllers/aiController');

const app = express();
const PORT = process.env.PORT || 5050;
const JWT_SECRET = process.env.JWT_SECRET || 'colorvista_super_secret_key_12345';

// Middlewares
app.use(cors());
app.use(express.json());

// Ensure Uploads folder exists
const uploadsDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir, { recursive: true });
}

// Serve uploaded images statically
app.use('/uploads', express.static(uploadsDir));

// Multer Storage Configuration
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadsDir);
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    cb(null, file.fieldname + '-' + uniqueSuffix + path.extname(file.originalname));
  }
});
const upload = multer({ storage });

// JWT Authentication Middleware
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];
  
  if (!token) {
    return res.status(401).json({ error: 'Access token required' });
  }

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) {
      return res.status(403).json({ error: 'Invalid or expired token' });
    }
    req.user = user;
    next();
  });
};

// --- ROUTES ---

// 1. Authentication Routes
app.post('/api/auth/signup', authController.signup);
app.post('/api/auth/login', authController.login);
app.get('/api/auth/me', authenticateToken, authController.getCurrentUser);

// 2. Color & Wallpaper Catalog Routes
app.get('/api/catalog/colors', catalogController.getColors);
app.get('/api/catalog/colors/:shade', catalogController.getColorByShade);
app.get('/api/catalog/wallpapers', catalogController.getWallpapers);

// 3. User Project Routes (Requires authentication)
app.post('/api/projects', authenticateToken, upload.fields([
  { name: 'original_image', maxCount: 1 },
  { name: 'segmented_image', maxCount: 1 }
]), projectController.createProject);
app.get('/api/projects', authenticateToken, projectController.getProjects);
app.get('/api/projects/:id', authenticateToken, projectController.getProjectById);
app.delete('/api/projects/:id', authenticateToken, projectController.deleteProject);

// 4. AI & Computer Vision Routes
app.post('/api/ai/segment', upload.single('image'), aiController.segmentRoom);
app.post('/api/ai/depth', upload.single('image'), aiController.estimateDepth);
app.post('/api/ai/stitch', upload.array('images', 12), aiController.stitchPanorama);
app.post('/api/ai/suggest', aiController.getDesignSuggestions);

// Root Endpoint
app.get('/', (req, res) => {
  res.json({
    name: 'ColorVista AI Backend API',
    status: 'Running',
    version: '1.0.0'
  });
});

// Start Server
app.listen(PORT, () => {
  console.log(`=========================================`);
  console.log(`ColorVista AI Backend Server running at:`);
  console.log(`http://localhost:${PORT}`);
  console.log(`=========================================`);
});
