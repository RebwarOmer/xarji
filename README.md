# Xarji | خەرجی

**Xarji (خەرجی)** is a personal finance, expense, income, and debt (*Qarz*) tracker designed for fast everyday money management in **Kurdish Sorani (RTL)** and **English (LTR)**.

Xarji is available in **two editions** across this repository so you can choose between **cloud-synced browser access** and **private offline-first native mobile apps**:

| Edition | Branch | Best For | Storage & Sync | Auth |
|---|---|---|---|---|
| **Web App** | `main` | Browser access from any device (desktop, laptop, tablet, phone) with cloud storage & automatic multi-device sync | Cloud PostgreSQL (e.g. Neon), encrypted at rest | Google OAuth 2.0 |
| **Android App** | `mobile-version` | Native, fast, offline-first tracking on Android phones & tablets | On-device SQLite (`xarji.db`) + JSON backup/restore | Local display name (no login required) |
| **iOS App** | `mobile-version` | Native, fast, offline-first tracking on iPhone & iPad | On-device SQLite (`xarji.db`) + JSON backup/restore | Local display name (no login required) |

---

## Core Features

- **Expense Tracking** — Log daily purchases with item name, amount (IQD), category, date, optional notes, and an option to automatically deduct an expense from your income balance.
- **Income Tracking** — Track income sources, amounts, dates, and net balance (including clear negative-balance indicators when expenses exceed income).
- **Qarz (Debt) Manager** — Track money you owe or are owed, including total amount, remaining balance, monthly payment targets, due dates, and one-tap partial or full repayments.
- **Passcode Lock for Sensitive Tabs** — Protect your **Income** and **Qarz** sections behind a dedicated passcode lock so casual glances at your daily expense screen never reveal your salary or debts.
- **Analytics Dashboard** — Visual breakdown of spending across **This Week**, **This Month**, or a **Custom Date Range**: total spent, purchase count, daily average, active days, daily spending chart, category breakdown, top items, and most expensive purchases.
- **Money Log** — Searchable, date-filterable, paginated ledger of all your financial records.
- **Custom Categories** — Comes with 12 built-in categories (`Food & Drinks`, `Transportation`, `Housing`, `Bills & Utilities`, `Entertainment`, `Shopping`, `Health`, `Education`, `Travel`, `Work`, `Gifts`, `Other`) plus full support for creating and deleting custom categories with icons.
- **Bilingual UI (Kurdish Sorani & English)** — Full RTL Sorani Kurdish layout with bundled `Rudaw` typography alongside LTR English.
- **Dark & Light Themes** — Clean slate/white light mode and deep navy/mint-coral dark mode, persisted across sessions.
- **Cross-Edition JSON Backup & Restore** — Export your entire dataset (expenses, income, debts, and custom categories) to JSON and import it seamlessly between the **Web** and **Mobile (Android / iOS)** editions.

---

## Why Is There a Web Version?

While the mobile apps are built for speed and 100% offline privacy on a single device, the **Web version** (`main` branch) exists for users who need:

1. **Instant Browser Access Everywhere** — Open Xarji from any computer, laptop, work machine, tablet, or phone browser without installing an APK or sideloading an IPA.
2. **Cloud Storage & Multi-Device Sync** — Your records live in a hosted **PostgreSQL** database (such as Neon), so logging a purchase on your phone browser immediately updates the dashboard on your laptop.
3. **Encrypted Cloud Privacy** — Even though your data is stored in the cloud, sensitive fields (`item_name`, `amount`, `note`, `source`, `title`, `total_amount`, `remaining_balance`, and `monthly_payment`) are encrypted at rest via Laravel's `SafeEncrypted` cast and strictly scoped to your authenticated user account.
4. **Zero-Password Sign-In** — Authenticate with your Google account via Google OAuth 2.0 (Laravel Socialite); no passwords to remember or store.
5. **Easy Self-Hosting** — Ships with a production multi-stage `Dockerfile` (Node 22 + Composer + PHP 8.3 FPM + Nginx + Supervisor) for one-click deployment on Render or any Docker host.

> **Using both?** You can export a JSON backup from the Web app under **Settings → Backup** and import that exact file directly into the Android or iOS app (or vice versa).

---

## Mobile Version (Android & iOS)

The mobile edition lives on the `mobile-version` branch and is built with **Flutter** from a single codebase targeting both **Android** and **iOS** (plus desktop SQLite FFI support).

- **Offline-First & Private:** Everything is stored locally on your device in an SQLite database (`xarji.db`). No internet connection, cloud server, or account registration is required.
- **Single Local Profile:** Customize your display name, theme, language, passcode lock, and custom categories directly in **Settings** — all persisted locally.
- **Portable Backups:** Export and restore full JSON backups using the native file picker on Android and the iOS Files app, compatible with the Web version's JSON schema.

### Android Version

#### Installing the Pre-Built APK
1. Go to the [**GitHub Releases**](https://github.com/RebwarOmer/xarji/releases) page.
2. Download **`Xarji-Android-release.apk`** from the latest release.
3. Open the downloaded `.apk` file on your Android device. If prompted, allow **Install unknown apps** for your browser or file manager, then tap **Install**.

#### Android Technical Details
- **Application ID:** `com.xarji.mobile`
- **Database:** On-device SQLite via `sqflite`
- **Build Toolchain:** Flutter (stable), JDK 17/21, Gradle `9.5.0`, Android Gradle Plugin `9.3.1`, Kotlin `2.4.20`

#### Building Android from Source
```bash
git clone https://github.com/RebwarOmer/xarji.git
cd xarji
git checkout mobile-version
cd mobile
flutter pub get
flutter build apk --release --no-tree-shake-icons
```
The release APK will be generated at:
`mobile/build/app/outputs/flutter-apk/app-release.apk`

> **Why `--no-tree-shake-icons`?** Custom category icons are stored dynamically in SQLite by icon codepoint; passing `--no-tree-shake-icons` ensures Material icons referenced dynamically at runtime are never stripped out.

---

### iOS Version

#### Installing the Pre-Built Unsigned IPA
Because Xarji is open-source and distributed without a paid Apple Developer App Store listing, the iOS release is published as an **unsigned `.ipa`** that you can sideload onto any iPhone or iPad:

1. Go to the [**GitHub Releases**](https://github.com/RebwarOmer/xarji/releases) page.
2. Download **`Xarji-iOS-unsigned.ipa`** from the latest release.
3. Sideload the `.ipa` using one of the following tools:
   - **SideStore** *(recommended — refreshes apps on-device over Wi-Fi without needing a PC after initial setup)*
   - **AltStore**
   - **Sideloadly** (Windows / macOS)
   - **TrollStore** (on supported iOS versions — permanent install with no 7-day refresh)
4. On first launch (when signing with a free Apple ID), go to **Settings → General → VPN & Device Management**, select your Apple ID, and tap **Trust**.

#### iOS Technical Details
- **Display Name:** `Xarji | خەرجی`
- **Database:** On-device SQLite via `sqflite`
- **Backups:** Native iOS Files app integration via `file_picker` for importing and exporting `.json` backups (including backups exported from the Web version)
- **CI Packaging:** Compiled unsigned on `macos-latest` (`flutter build ios --release --no-codesign --no-tree-shake-icons`) and packaged as `Payload/Runner.app` inside `Xarji-iOS-unsigned.ipa`.

#### Building iOS from Source (macOS + Xcode Required)
```bash
git clone https://github.com/RebwarOmer/xarji.git
cd xarji
git checkout mobile-version
cd mobile
flutter pub get

# Run directly on a connected iPhone or iOS Simulator
flutter run

# Or build an unsigned release bundle for sideloading
flutter build ios --release --no-codesign --no-tree-shake-icons
mkdir -p dist/Payload
cp -r build/ios/iphoneos/Runner.app dist/Payload/
(cd dist && zip -qr Xarji-iOS-unsigned.ipa Payload)
```

---

## Automated Mobile CI/CD (GitHub Actions)

The workflow at `.github/workflows/release-mobile.yml` (on `mobile-version`) automatically builds and publishes both mobile binaries:

- **Trigger:** Push any `v*` tag (e.g. `v1.0.1`) or run **Actions → Build & Release Mobile (Android APK + iOS Unsigned IPA) → Run workflow** manually.
- **`build-android` (`ubuntu-latest`):** Sets up JDK 21 + Flutter stable and builds `Xarji-Android-release.apk`.
- **`build-ios` (`macos-latest`):** Sets up Flutter stable, builds `Runner.app` unsigned, and zips `Xarji-iOS-unsigned.ipa`.
- **`publish-release`:** Attaches both `Xarji-Android-release.apk` and `Xarji-iOS-unsigned.ipa` to the corresponding GitHub Release.

---

## Web Version Setup & Self-Hosting (`main` Branch)

### Stack
- **Backend:** PHP 8.3+, Laravel 13, Inertia.js v3, Laravel Socialite (Google OAuth)
- **Frontend:** React 19, Vite 7, Tailwind CSS 4, Lucide Icons
- **Database:** PostgreSQL (e.g. Neon) or SQLite for local development
- **Deployment:** Single-container Docker image (Nginx + PHP-FPM + Supervisor)

### Prerequisites
- **PHP 8.3+** (with `pdo_pgsql` or `pdo_sqlite`, `mbstring`, `openssl`, `xml`)
- **Composer**
- **Node.js 22+** and **npm**
- **Google Cloud OAuth 2.0 credentials**

### 1. Clone the Web Branch
```bash
git clone https://github.com/RebwarOmer/xarji.git
cd xarji
git checkout main
```

### 2. Configure Google OAuth
1. Open [Google Cloud Console](https://console.cloud.google.com/) → **APIs & Services → Credentials → Create Credentials → OAuth client ID** (**Web application**).
2. Add your **Authorized redirect URI**:
   - Local development: `http://localhost:5000/api/auth/google/callback`
   - Production: `https://<your-domain>/api/auth/google/callback`
3. Save the **Client ID** and **Client Secret**.

### 3. Configure the Backend (`backend/`)
```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
```

Edit `backend/.env` with your database and Google OAuth settings:
```env
APP_NAME=Xarji
APP_ENV=local
APP_DEBUG=true
APP_URL=http://localhost:5000

# Cloud PostgreSQL (e.g. Neon pooled connection string with sslmode=require)
DB_CONNECTION=pgsql
DB_URL=postgresql://user:password@your-neon-host/dbname?sslmode=require

# Or use SQLite for quick local testing:
# DB_CONNECTION=sqlite

GOOGLE_CLIENT_ID=your-google-client-id.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=your-google-client-secret
GOOGLE_REDIRECT_URI=http://localhost:5000/api/auth/google/callback
```

> **Important:** Back up your `APP_KEY`. All encrypted financial fields (`SafeEncrypted`) rely on `APP_KEY` — changing or losing it makes previously stored encrypted values unreadable.

Run database migrations and start the server:
```bash
php artisan migrate
php artisan serve --port=5000
```

### 4. Build or Run the Frontend (`frontend/`)
In a second terminal from the repository root:
```bash
cd frontend
npm install

# Development (HMR)
npm run dev

# Or production asset build (outputs to backend/public/build)
npm run build
```

Open `http://localhost:5000` in your browser and sign in with Google.

### 5. Deploying with Docker (Render / Self-Hosted)
The root `Dockerfile` builds the React/Inertia bundle and serves Laravel through Nginx + PHP-FPM on port `10000` (auto-running `php artisan migrate --force` on startup via `docker/start.sh`):

```bash
docker build -t xarji-web .
docker run -p 10000:10000 \
  -e APP_ENV=production \
  -e APP_DEBUG=false \
  -e APP_KEY=base64:your-generated-key \
  -e APP_URL=https://your-domain.com \
  -e DB_CONNECTION=pgsql \
  -e DB_URL=postgresql://... \
  -e GOOGLE_CLIENT_ID=... \
  -e GOOGLE_CLIENT_SECRET=... \
  -e GOOGLE_REDIRECT_URI=https://your-domain.com/api/auth/google/callback \
  -e SESSION_SECURE_COOKIE=true \
  xarji-web
```

> A lightweight `/ping` endpoint (`GET /ping`, rate-limited) is included for uptime/cron health checks on platforms like Render.

---

## Repository Structure

```text
Branch: main (Web Edition)
├── backend/                  # Laravel 13 API, Inertia controllers, encrypted Eloquent models, migrations
├── frontend/                 # React 19 + Inertia.js + Tailwind CSS 4 UI (Kurdish RTL & English LTR)
├── docker/                   # Nginx template, Supervisor config, container startup script
└── Dockerfile                # Multi-stage production Docker build (Node 22 + Composer + PHP 8.3 FPM)

Branch: mobile-version (Android & iOS Edition)
├── mobile/                   # Flutter app (Android + iOS + desktop SQLite FFI)
│   ├── lib/
│   │   ├── providers/        # State management (Auth, Transactions, Debts, Lock, Settings)
│   │   ├── screens/          # Dashboard, Expenses, Income, Qarz, Money Log, Settings
│   │   ├── services/         # Local SQLite DatabaseHelper & web storage fallback
│   │   ├── utils/            # Kurdish (ku) & English (en) localization
│   │   └── widgets/          # Custom charts & category badges
│   ├── android/              # Android Gradle project (Gradle 9.5.0 / AGP 9.3.1 / Kotlin 2.4.20)
│   └── ios/                  # iOS Xcode project (unsigned IPA sideload target)
└── .github/workflows/
    └── release-mobile.yml    # Automated Android APK + iOS Unsigned IPA build & GitHub Release pipeline
```

---

## License

MIT License — see [`LICENSE`](LICENSE) for details.
