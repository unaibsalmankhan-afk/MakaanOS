# TameerPro — Google Play Store Launch Guide

## 1. Change App Name or Package ID (Optional)
- **App Display Name**: `android/app/src/main/AndroidManifest.xml` (`android:label="TameerPro"`)
- **Application ID**: `android/app/build.gradle.kts` (`applicationId = "com.tameerpro.tameer_pro"`)

## 2. Generate Your Play Store Upload Keystore
Run once on your computer (keep the `.jks` file & passwords safe — Google Play requires the same key for future updates):

```bash
keytool -genkey -v -keystore android/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android/key.properties` (never commit this file to Git):
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=../upload-keystore.jks
```

## 3. Build Release App Bundle (`.aab`) for Play Store
```bash
flutter pub get
flutter test
flutter build appbundle --release
```
Output file: `build/app/outputs/bundle/release/app-release.aab`

## 4. Google Play Console Checklist
1. Register a Google Play Developer account (one-time USD 25 fee).
2. Create a new app → upload `app-release.aab` under **Testing → Closed Testing** (required for personal accounts: 12 testers opted in for 14 days) or **Production**.
3. Prepare store assets:
   - App Icon: `512 x 512 px` PNG
   - Feature Graphic: `1024 x 500 px` PNG
   - Phone Screenshots: at least 2–4 screenshots (Dashboard, Calculator, Site Khata, Marketplace, 2D House Plans)
   - Privacy Policy URL (required even for offline apps)
4. Complete **Data Safety**, **Content Rating (IARC)**, and **Target Audience** declarations, then submit for review.

## 5. Future Cloud Upgrade (Firebase + Google Cloud)
When you are ready for live multi-user sync, real OTP/Google Sign-In, live contractor leads, and cloud photo uploads:
- Connect Firebase Auth + Cloud Firestore + Cloud Storage
- Replace `lib/core/local_storage.dart` sync hooks inside `lib/state/app_state.dart` with Firestore repositories.
