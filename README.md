<div align="center">

# kcal — AI Nutrition & Calorie Tracker

**Full-Stack Flutter Mobile & Web Application with On-Device ONNX Food Recognition, Nutrition Facts Tables, 7-Day Calorie & Hydration Diary, and Interactive Mobile Showcase**

[![Live Demo](https://img.shields.io/badge/Live_Demo-Launch_App-1F7A3E?style=for-the-badge&logo=googlechrome&logoColor=white)](https://basitghanidev.github.io/ai-nutrition-tracker/)
[![Flutter](https://img.shields.io/badge/Flutter-3.41%2B-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11%2B-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![ONNX Runtime](https://img.shields.io/badge/ONNX_Runtime-1.28-005CED?style=flat-square&logo=onnx&logoColor=white)](https://onnxruntime.ai)
[![Hugging Face](https://img.shields.io/badge/Model-Food--101_EfficientNet--B0-FFD21E?style=flat-square&logo=huggingface&logoColor=black)](https://huggingface.co/Lumia101/Food101-EfficientNet-B0)
[![Gemini Vision](https://img.shields.io/badge/Optional_AI-Gemini_2.5_Flash-4285F4?style=flat-square&logo=googlegemini&logoColor=white)](https://ai.google.dev)

![kcal Portfolio Showcase](docs/portfolio_thumbnail.png)

</div>

---

## Overview

**kcal** is a cross-platform nutrition and meal-tracking application built with Flutter for Android, iOS, and Web. Designed for **zero-setup usability**, every core workflow—on-device AI food recognition, reference meal scanning, live OpenFoodFacts lookup, Nutrition Facts analysis, and 7-day calorie & hydration logging—works immediately with **zero API keys**.

When accessed on desktop browsers, the web app automatically frames itself inside a responsive `390×844` smartphone showcase (`PortfolioShowcaseFrame`), while rendering natively full-screen on mobile viewports and compiled Android/iOS binaries.

---

## Core Capabilities

| Feature | Implementation Highlights |
|---|---|
| **Offline AI Food Scanner** | Bundled `18.85 MB` `Lumia101/Food101-EfficientNet-B0` ONNX model executing client-side via `flutter_onnxruntime` (Android/iOS/Desktop) and `onnxruntime-web` (Browser), with EXIF orientation baking & 80% center-viewfinder crop. |
| **Zero-Camera Reference Samples** | One-tap **Hamburger**, **Salad Bowl**, **Fruits**, and **Pumpkin** sample pills inside the scanner screen so web/desktop visitors can test scan results instantly. |
| **Nutrition Facts Table** | Live portion scaling (`0.5x`, `1.0x`, `1.5x`, `2.0x`) across Calories, Protein, Carbohydrates, Dietary Fiber, Sugars, Fat, Sodium, and `% Daily Value` alongside Breakfast/Lunch/Dinner/Snack meal logging. |
| **Optional Multimodal Vision AI** | Optional **Gemini 2.5 Flash Vision** integration (configurable in **Profile → Settings**) for arbitrary homemade dishes with gram-level macro extraction and explicit non-food filtering. |
| **Daily Calorie & Water Diary (`/history`)** | Interactive 7-day calorie bar chart, circular daily target gauge, Protein/Carbs/Fat macro bars, `+250 ml` daily hydration tracker, and quick-add manual calorie entry. |
| **Live Nutrition Search & Favorites** | Instant search over curated foods + live **OpenFoodFacts** REST API (`search.openfoodfacts.org`), custom food creation, recipes, and persistent local storage via `SharedPreferences`. |
| **Camera Lifecycle & Picker Safety** | Hardware camera disposes automatically before opening results or picking from gallery; gallery picker enforces Android Photo Picker (`useAndroidPhotoPicker = true`) and filters non-image video files. |

---

## Zero-Key Mode vs. Optional Cloud Extensions

| Capability | Default (Zero Keys) | Optional Gemini / Local HF |
|---|---|---|
| **Food photo classification** | Built-in `Food-101` ONNX (`101` dishes, offline) | `Gemini 2.5 Flash Vision` (any dish) or local Python `nateraw/food` |
| **Sample meal demo** | One-tap Hamburger, Salad, Fruits, Pumpkin samples | Works with zero setup |
| **Nutrition search** | Curated catalog + live `OpenFoodFacts` API | Same |
| **Daily calorie & water logs** | Persisted locally via `SharedPreferences` | Same |

---

## Design System & Visual Theme

Built with high-contrast health-oriented tokens, crisp borders, and layered elevation shadows (`AppColors` & `AppShadows`):

| Token | Hex | Role |
|---|---|---|
| **Primary Forest Green** | `#1F7A3E` (`#145229` dark) | Brand identity, primary CTAs, progress rings, launcher icon |
| **Terracotta Coral** | `#E85A47` | Highlight accents, carousel indicators, macro callouts |
| **Indigo Lavender** | `#5D579E` | Weekly progress banner & carb metrics |
| **Warm Cream Surface** | `#FAF3E8` | Nutrition cards, segmented tabs, profile icon frames |
| **Mint Surface** | `#E7F3E9` | Recipe cards, hydration tracker, active match pills |
| **Typography** | `Signika` + `Nunito` | Bundled local variable fonts |

Theme tokens and zero-key architecture details are also viewable inside the app under **Profile → About App & Theme**.

---

## System Architecture

```mermaid
flowchart LR
    UI["Flutter UI (GoRouter + Feature Modules)"] --> Repo["NutritionRepository (ChangeNotifier)"]
    Repo --> Local["PreferencesService (SharedPreferences)"]
    Repo --> OFF["OpenFoodFactsService (Live Search REST API)"]
    UI --> Scanner["ScanFoodScreen (Camera / Photo Picker / Samples)"]
    Scanner --> AI["HuggingFaceFoodService (Inference Orchestrator)"]
    AI -->|"1. Optional Key"| Gemini["Gemini 2.5 Flash Vision API"]
    AI -->|"2. Optional Local"| FastAPI["backend/hf_food_server.py (FastAPI + nateraw/food)"]
    AI -->|"3. Default Offline / Web"| ONNX["OnDeviceFoodOnnxService (food101_efficientnet_b0.onnx)"]
```

---

## Project Structure

```text
ai-nutrition-tracker/
├── .github/workflows/
│   └── deploy-web.yml                 # Automated Flutter Web CI/CD build & Pages deployment
├── android/                           # Android config, adaptive kcal icons, ProGuard ONNX rules
├── assets/
│   ├── fonts/                         # Bundled Signika & Nunito variable fonts
│   ├── icons/                         # Custom Figma vector icons
│   ├── images/                        # Brand wordmarks, vector illustrations, studio food photos
│   └── models/
│       └── food101_efficientnet_b0.onnx # 18.85 MB Food-101 EfficientNet-B0 ONNX model
├── backend/
│   ├── hf_food_server.py              # Optional FastAPI inference server (nateraw/food)
│   └── requirements.txt
├── docs/                              # Portfolio & showcase graphics
├── ios/                               # iOS Runner config & kcal AppIcon set
├── lib/
│   ├── main.dart                      # App entrypoint + PortfolioShowcaseFrame wrapper
│   ├── data/
│   │   ├── repositories/              # NutritionCatalog & NutritionRepository
│   │   └── services/                  # ONNX, HF/Gemini Vision, OpenFoodFacts, Preferences
│   ├── domain/
│   │   └── models/                    # FoodItem, RecipeItem, MealLogEntry, UserProfile, FoodScanResult
│   └── ui/
│       ├── core/                      # AppRouter, AppColors/AppShadows, AppTheme, shared widgets
│       └── features/                  # Splash, Onboarding, Home, Search, Scan, History, Favorites, Profile
├── test/
│   └── widget_test.dart               # Automated widget & service test suite (11 tests)
└── web/                               # PWA manifest, icons, onnxruntime-web loader
```

---

## Local Development

### Run Flutter App & Tests
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter build web --release
```

### Optional Local Python Inference Server (`nateraw/food`)
```bash
cd backend
python -m venv .venv
.venv\Scripts\activate      # Windows (or `source .venv/bin/activate` on macOS/Linux)
pip install -r requirements.txt
uvicorn hf_food_server:app --host 0.0.0.0 --port 8000
```

---

## Design Credit & Acknowledgments

- **UI Design Kit**: Base screen layouts and vector illustrations inspired by the free [**Nutrition App UI**](https://www.figma.com/design/81mrNIpdW1mKOdyGt2oca9/Nutrition-App-UI) file from the **Figma Community**, adapted and extended with an enhanced color/elevation system, Nutrition Facts Table, 7-day calorie & hydration diary, and responsive desktop showcase frame.
- **Open-Source Models & Nutrition Data**:
  - [Lumia101/Food101-EfficientNet-B0](https://huggingface.co/Lumia101/Food101-EfficientNet-B0) & [nateraw/food](https://huggingface.co/nateraw/food) (Food-101)
  - [OpenFoodFacts](https://world.openfoodfacts.org/) open nutrition database

