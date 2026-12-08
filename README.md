# kcal — AI Nutrition & Calorie Tracker

A full-stack Flutter mobile & web application featuring **on-device ONNX food recognition**, **Nutrition Facts breakdown tables**, **7-day calorie & hydration tracking**, and **live OpenFoodFacts search**.

When opened on a desktop browser (such as a portfolio site or embedded `<iframe>`), the app automatically presents itself inside an interactive **smartphone showcase frame** while remaining native full-screen on Android, iOS, and mobile browsers.

---

## Key Features

- **On-Device AI Food Scanner (`Lumia101/Food101-EfficientNet-B0` ONNX)**
  - Runs offline inside Android, iOS, and Web (`onnxruntime-web`) via `flutter_onnxruntime` (`18.85 MB` single-file ONNX model — no paid cloud credits required).
  - Includes one-tap **Reference Food Samples** (`Hamburger`, `Salad Bowl`, `Fruits`, `Pumpkin`) on the camera screen so portfolio visitors without a physical camera can test scanning immediately.
  - Supports instant **Gallery Photo Picker** (photo-filtered) and live device camera capture with automatic camera shutdown when viewing results.
- **Optional Gemini 2.5 Flash Vision Support**
  - Configure an optional Google AI Studio Gemini API key in **Profile → Settings** to identify any homemade or regional meal (biryani, rice bowls, curries, mixed plates) with custom gram-level nutrition estimates.
- **Interactive Nutrition Facts Table**
  - Displays portion-scaled Calories, Protein, Carbohydrates, Dietary Fiber, Sugars, Fat, Sodium, and `% Daily Value` (`0.5x`, `1.0x`, `1.5x`, `2.0x`), plus Breakfast/Lunch/Dinner/Snack meal logging.
- **Daily Calorie, Macro & Water Diary (`/history`)**
  - Interactive 7-day bar selector, circular calorie target progress, Protein/Carbs/Fat macro bars, `+250 ml` daily hydration tracker, and quick-add manual logging.
- **Live Nutrition Search & Favorites**
  - Instant local + live [OpenFoodFacts](https://world.openfoodfacts.org/) search, custom food creation, recipes, and persistent favorites via `SharedPreferences`.

---

## Portfolio Live Demo Deployment

### 1. Build for Web (Vercel / Netlify / Firebase Hosting / GitHub Pages)
```bash
flutter build web --release
```
Deploy the generated `build/web` directory to Vercel, Netlify, Firebase Hosting, or GitHub Pages.

### 2. Embed Inside Your Portfolio Website
Add an `<iframe>` on your portfolio project page pointing to your deployed URL:
```html
<iframe
  src="https://your-kcal-demo-url.vercel.app"
  title="kcal AI Nutrition Tracker Live Demo"
  width="100%"
  height="860"
  style="border: none; border-radius: 24px;"
  allow="camera"
></iframe>
```
Desktop visitors (`width >= 600px`) automatically see the interactive mobile bezel showcase frame; mobile visitors get the native full-screen app.

---

## Local Development

### Flutter App (Android / iOS / Web)
```bash
flutter pub get
flutter test
flutter build apk --debug
flutter build web --release
```

### Optional Local Python HF Backend (`nateraw/food`)
```bash
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn hf_food_server:app --host 0.0.0.0 --port 8000
```
