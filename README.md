# ColorVista AI – Smart Interior Paint & Wallpaper Visualizer

ColorVista AI is a premium AI-powered interior visualizer application designed to help users instantly preview paint colors, wallpapers, and finishes inside their rooms. It leverages advanced Computer Vision, GPU-based Canvas masking, and NLP design suggestions to deliver a near-photorealistic, high-performance visualization experience.

📱 **Live Demo Preview**: [https://web-two-indol-83.vercel.app](https://web-two-indol-83.vercel.app)

---

## ✨ Core Features

1. **AI Room Painting Engine**: Uses custom GPU color-matrix filtering inside Flutter canvas layers. Retains room shadows, specular lighting reflections, and grain details, preventing flat, cartoonish painting.
2. **Interactive Tapping & Segmentation**: Divides rooms into Left Wall, Right Wall, and Ceiling. Tapping any area instantly isolates it and paints the selection.
3. **Camera & Gallery Picker**: Full support for device cameras and galleries. Users can capture or upload custom photos, prompting native browser permissions.
4. **Interactive 360° Panorama Viewer**: Cylindrical coordinate mapping algorithm that supports drag-to-rotate, pinch-to-zoom, and tap-to-paint directly within 360° scans.
5. **AI Interior Decorator**: Mapped prompt matching suggesting accent walls, ceiling options, furniture, and decor layout schemes.
6. **Cost & Quantity Calculator**: Calculates square footage coverage, paint volume (gallons needed), wallpaper rolls, material costs, and labor costs.
7. **Comprehensive Catalogs**: Seeded with **1000+ detailed paint shades** from major brands (Dulux, Sherwin-Williams, Asian Paints, Jotun, etc.) and **500+ wallpaper categories** (Concrete, Minimal, Wood, Kids, Marble).

---

## 🛠️ Technology Stack

- **Frontend Client**: Flutter (Cross-platform Android, iOS, Web)
- **State Management**: Provider (Offline-first automatic cache fallbacks)
- **Backend API Server**: Node.js, Express
- **Database**: SQLite (Highly portable, self-contained file database)
- **ML & Computer Vision**: Python 3 (OpenCV, SIFT/ORB feature matching, NumPy)
- **Hosting**: Vercel Production deployment

---

## 📁 Repository Structure

```text
├── backend/                  # Node.js Express server
│   ├── config/               # Database wrapper & seeds
│   │   ├── db.js             # SQLite init script
│   │   └── seeds.js          # Catalog seeding engine (1000+ paints, 500+ wallpapers)
│   ├── controllers/          # Request logic (Auth, Catalog, Projects, AI)
│   ├── server.js             # API Express entry point
│   └── package.json          # Node dependencies
│
├── mobile/                   # Flutter cross-platform client
│   ├── lib/
│   │   ├── models/           # Data models (Paint, Wallpaper, Project)
│   │   ├── providers/        # AppState provider (Undo/Redo & cache fallbacks)
│   │   ├── screens/          # Splash, Login, Home, Viewer, Library, Calculator, AI chat
│   │   ├── themes/           # Glassmorphic UI design themes (Apple Vision Pro style)
│   │   ├── widgets/          # Visualizer painters & cylindrical 360 controllers
│   │   └── main.dart         # Flutter entry, routers
│   └── pubspec.yaml          # Flutter package configuration
│
└── ml/                       # Python Computer Vision scripts
    ├── segmentation/         # Wall segmentation mask emulator
    ├── depth_estimation/     # Grayscale depth map coordinates extractor
    ├── panorama/             # Cylindrical panorama stitcher (OpenCV SIFT/ORB)
    └── recommendation/       # AI interior decorator palette recommendation
```

---

## 🚀 Local Quickstart Guide

### 1. Initialize & Start the Backend
Navigate to the `backend` folder, install dependencies, and seed the SQLite database:
```bash
cd backend
npm install
node config/seeds.js   # Seeds the color/wallpaper database
node server.js         # Starts server on http://localhost:5050
```

### 2. Launch the Flutter App
Ensure you have an emulator active or targeting web browsers:
```bash
cd mobile
flutter pub get
flutter run
```

### 3. Executing Python ML Services
You can run the computer vision tasks manually using test images:
```bash
# Generate wall segmentation mask
python ml/segmentation/segmentation.py --image "room.jpg" --output "mask.png"

# Stitch panoramic sweeps
python ml/panorama/panorama.py --images "img1.jpg" "img2.jpg" "img3.jpg" --output "pano.jpg"

# Get palette recommendations
python ml/recommendation/recommendation.py --prompt "I want a calm luxury bedroom"
```

---

## 🌐 Deploying to Vercel (Mobile Web Access)

The static Flutter web builds can be hosted on Vercel:
```bash
# 1. Compile Flutter production web bundle
cd mobile
flutter build web

# 2. Deploy static folder to Vercel
cd build/web
npx vercel login
npx vercel --prod
```
When running on mobile browsers, the application will automatically catch local connection errors and trigger **Offline Fallback Mode**, allowing users to test picking gallery photos and visualizer paint fills completely offline!
