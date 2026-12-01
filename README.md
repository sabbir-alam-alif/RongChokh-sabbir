# RongChokh (রংচোখ) — Ready-to-Use Flutter Project

Offline-first Mobile Color Detection & Personalized Color Accessibility Application built according to the RongChokh Engineering Blueprint.

## Included End-to-End Flow
1. **User Login & Registration** (`lib/features/auth/login_screen.dart`) — Offline SQLite (mobile) / SharedPreferences (web/desktop) with `is_new_user` check.
2. **Authorized Color Blind Screening** (`lib/features/screening/`):
   - Screen Calibration Checklist (80%+ brightness, Eye Comfort/Night Light off).
   - **Ishihara Plate Test** (procedurally rendered dot-matrix plates for Protan/Deutan screening).
   - **Farnsworth D-15 Test** (15 standard Munsell-calibrated caps + Confusion Angle & Total Error Score calculation).
3. **Auto-Correction 3×3 Daltonization Matrix** (`lib/core/color_engine/color_math.dart` & `assets/shaders/daltonize.frag`).
4. **Personalized Color Adjustment** (Intensity Slider, Contrast Boost, Hue Shift).
5. **All 7 Core Features** (`lib/features/modules/`):
   - Color Detection (Shades of Gray + CIELAB + CIEDE2000 + Bangla/English TTS)
   - Personalized Accessibility Live Filter (Camera + Original/Corrected/Simulated toggle)
   - Real-Time Groceries Ripeness Classifier (HSV Histogram for Mango/Banana/Tomato)
   - Map & Transit Line Helper (Offline Dhaka Metro Rail Graph + Dijkstra Shortest Path + Solid/Dashed/Dotted lines)
   - Electronic Components (IEC 4-Band Resistor Calculator + Wire/Band Scanner)
   - Graph & Chart Hatch Overlay (Diagonal, Dots, Crosshatch, Horizontal bars)
   - Website & App UI Check (Screenshot CVD Simulation + Accessibility Audit)

---

## How to Run in VS Code (5 Minutes)

1. **Unzip** `RongChokh_Flutter_Project.zip` and open the `RongChokh` folder in **VS Code**.
2. Open the VS Code terminal (`Ctrl + ~`) and generate the native Android/iOS/Web wrapper folders for your installed Flutter SDK:
   ```bash
   flutter create . --project-name rongchokh
   ```
   *(This keeps all your `lib/`, `assets/`, and `pubspec.yaml` files intact while generating clean Android/iOS build files.)*
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. **Android Camera Permission:** Open `android/app/src/main/AndroidManifest.xml` and ensure this line is above `<application>`:
   ```xml
   <uses-permission android:name="android.permission.CAMERA"/>
   ```
   Also set `minSdk = 21` in `android/app/build.gradle` (or `build.gradle.kts`).
5. Connect your Android phone via USB (with USB Debugging ON) or select Chrome/Emulator and run:
   ```bash
   flutter run
   ```

## Optional: Train Offline YOLOv8-Nano Model in Google Colab
Upload `colab/train_yolov8_rongchokh.ipynb` to Google Colab, train on your local Mango/Banana/Tomato/Resistor dataset, export the INT8 `.tflite` file, and place it inside `assets/models/`.
