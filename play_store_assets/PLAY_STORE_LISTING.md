# TameerPro — Ready-to-Paste Google Play Store Listing & Launch Checklist

## 1. Store Listing Copy (Copy & Paste into Google Play Console)

### App Name (Max 30 characters)
`TameerPro: Construction & QTO`

### Short Description (Max 80 characters)
`Construction cost calculator, DWG/PDF QTO, site khata, labor hazri & schedule.`

### Full Description (Max 4000 characters)
```text
TameerPro is your all-in-one construction super app designed for homeowners, builders, civil engineers, and contractors. Whether you are building a 3 Marla, 5 Marla, 10 Marla, or 1 Kanal house, TameerPro simplifies every step — from cost estimation and DWG/PDF Quantity Take-Off (QTO) to daily site khata, labor attendance (hazri), schedules, and verified contractor/material directories.

KEY FEATURES:

1. Construction Cost & BOQ Calculator (Live Monthly Rates)
- Instant Grey Structure & Complete Finishing estimates (Economy, A-Class, A+ Luxury).
- Presets for 3, 5, 7, 10 Marla, 1 Kanal, or custom sq. ft., plus Single/Double/Triple floors, Basement & Mumty.
- City-aware monthly Pakistan market rates (Lahore, Islamabad, Karachi, Rawalpindi, Multan, Faisalabad) with live refresh and custom dealer rate editing.
- Exact quantities for Cement bags, Awal Bricks, 60 Grade Steel, Sand, Crush/Bajri, and Labor.

2. DWG / DXF / PDF Drawing Import & Quantity Take-Off (QTO)
- Import architectural DWG, DXF, or PDF sheets and calibrate plot scale.
- Measure 9" outer walls, 4.5" partition walls, RCC slabs, floor tiles, columns, doors, and windows directly on the interactive blueprint canvas.
- Auto-deducts door & window openings and generates an instant BOQ with CSV export and 1-tap Save as Project.

3. Easy Construction Planning & Schedule (Gantt Timeline)
- Generate a full stage-by-stage construction schedule in 1 tap by selecting plot size & start date.
- Visual timeline bars, automatic expected handover date, +/- week auto-cascading dates, and custom milestone tracking.

4. Site Management: Khata, Labor Hazri & Daily Diary
- Manage multiple sites with budget progress tracking and pending dues (udhaar) alerts.
- 1-tap Labor Hazri (Present / Half-Day / Absent) with automatic monthly wage calculation.
- Maintain a daily site progress diary.

5. Services & Material Marketplace + 2D House Maps
- Browse verified Contractors (Thekedar), Architects, Plumbers, Electricians, and Material Suppliers by city, or post your own listing in Contractor Mode.
- Explore 2D floor plans (3 Marla to 1 Kanal) and an interactive step-by-step construction quality checklist.

6. 1-to-1 Online Consultation & Pro Subscriptions
- Book 1-to-1 online video/audio consultations and drawing reviews with verified PEC Civil Engineers, Structural Engineers, Architects & Quantity Surveyors.
- Flexible Starter Free, Builder Pro (2 free calls/month), and VIP Expert subscription plans.

Support & Inquiries: unaibsalmankhan@gmail.com
Simple, colorful, bilingual (English & Roman Urdu friendly), and works offline with local auto-save!
```

### Category, Developer Email & Subscriptions (Play Console)
- **Developer Contact Email**: `unaibsalmankhan@gmail.com`
- **Category**: `House & Home` (or `Tools`)
- **Tags**: `Construction`, `Calculator`, `Home Design`, `Project Management`, `Architecture`
- **Content Rating (IARC)**: `Everyone` / `PEGI 3`
- **Play Console Subscription Product IDs** (Monetize → Subscriptions):
  - `tameerpro_builder_pro_monthly` — Builder Pro (Rs. 1,499/mo, 2× 1-to-1 Expert Consultations)
  - `tameerpro_vip_expert_monthly` — VIP Architect & Contractor (Rs. 3,999/mo, up to 10× 1-to-1 Consultations)

---

## 2. Google Play Data Safety Form
- **In-app purchases / Subscriptions**: Handled via Google Play Billing (`in_app_purchase` plugin recommended when activating live Play Billing).
- **Local App Data**: Stored on-device; no third-party ad tracking SDKs.
- **Privacy Policy URL**: Host `play_store_assets/PRIVACY_POLICY.html` (already includes `unaibsalmankhan@gmail.com`) free on GitHub Pages or Google Sites and paste the HTTPS link in Play Console → **App content → Privacy policy**.

---

## 3. Exact Graphics Included in `play_store_assets/`
- `app_icon_512x512.png` → Upload under **Main store listing → App icon**
- `feature_graphic_1024x500.png` → Upload under **Main store listing → Feature graphic**
- **Phone Screenshots**: Capture 4–6 screenshots from your Android phone or emulator (Dashboard, DWG/PDF QTO, Easy Schedule, Calculator, Site Khata, 2D Maps) and upload under **Phone screenshots**.

---

## 4. Build Your Signed Release `.aab` (Run on Your Computer)

1. Generate your permanent upload keystore (run once, save passwords safely!):
```bash
cd tameer_pro/android
keytool -genkey -v -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

2. Copy `android/key.properties.example` to `android/key.properties` and put your real passwords:
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=../upload-keystore.jks
```

3. Build the signed Play Store App Bundle (`.aab`):
```bash
cd tameer_pro
flutter pub get
flutter test
flutter build appbundle --release
```
Your Play Store upload file will be at:
`build/app/outputs/bundle/release/app-release.aab`

---

## 5. Google Play Console Publishing Steps
1. Open [Google Play Console](https://play.google.com/console) and create a Developer Account (one-time USD 25 registration fee; verify ID + phone).
2. Click **Create app** → Name: `TameerPro` → Default language: `English` → App (Free).
3. Complete all items on the **Dashboard** (Privacy Policy, App Access, Ads = No, Content Rating, Target Audience = 18+, Data Safety, Main Store Listing).
4. Upload `app-release.aab`:
   - **Personal accounts (created after Nov 2023)**: Google requires **Closed Testing** with at least **12 opted-in testers for 14 consecutive days** before unlocking **Production** access. Invite 12 friends/colleagues via email list, share the opt-in link, and keep them opted in for 14 days.
   - **Organization accounts (D-U-N-S verified)**: Can submit directly to **Production**.
5. Once approved, click **Send changes for review** → TameerPro goes live on Google Play!
