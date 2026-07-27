# Xarji Mobile - Technical Documentation

Xarji Mobile is a fully offline, local-first personal finance tracker built with Flutter, SQLite, and Provider. It mirrors the core capabilities of the web dashboard while running natively on mobile and desktop platforms.

---

## 1. System Architecture

The application is structured around a **local-first** design using a layered model-view-controller paradigm:

```mermaid
graph TD
    UI[Views / Widgets] --> |Listen / Read| Providers[ChangeNotifier Providers]
    Providers --> |Queries| Services[SQLite Database Helper]
    Services --> |FFI / Mock FFI| DB[(Local SQLite Database / Web Memory)]
```

* **Storage Layer (`lib/services/database_helper.dart`):** Manages connection, schema initialization, and transactional queries. Uses `sqflite` on native platforms and a transient in-memory map structure for Chrome testing.
* **State Management (`lib/providers/`):** Separates core business concerns:
  - `AuthProvider` manages current user sessions and credentials.
  - `TransactionProvider` manages incomes, expenses, categories, and analytical statistics.
  - `LockProvider` manages security passcode status.
  - `SettingsProvider` coordinates currency formatting and system/light/dark theme modes.
* **Presentation Layer (`lib/screens/` & `lib/widgets/`):** Implements views (Scaffolds, Form fields, Bottom Sheets) and custom drawing elements (CustomPainter charts).

---

## 2. Local Database Schema

The SQLite schema consists of five primary tables with cascading foreign keys:

```mermaid
erDiagram
    users ||--o{ expenses : owns
    users ||--o{ income : owns
    users ||--o{ categories : manages
    users ||--|| locks : secures

    users {
        int id PK
        text name
        text password
    }
    expenses {
        int id PK
        int user_id FK
        text item_name
        real amount
        text category
        text note
        text spent_on
    }
    income {
        int id PK
        int user_id FK
        text source
        real amount
        text note
        text received_on
    }
    categories {
        int id PK
        int user_id FK
        text name
        text key
        int icon_code
    }
    locks {
        int id PK
        int user_id FK
        text passcode
        int is_locked
    }
```

### Self-Healing & Seeding Logic
1. **Dynamic Upgrades:** Upon login, the database automatically checks if the custom `categories` table exists. If absent (from legacy runs), it runs a silent creation patch and populates default categories.
2. **Default Categories:** Every new account is automatically seeded with 12 standard categories: *Food & Drinks, Transportation, Housing, Bills & Utilities, Entertainment, Shopping, Health, Education, Travel, Work, Gifts,* and *Other*.

---

## 3. Core Features & UX Flow

### A. Authentication
- **Registration & Login:** Verifies inputs against the local SQLite `users` table.
- **Auto-Login:** Registration immediately authenticates and transitions to the main dashboard.
- **Web Fail-safe:** Transient browser preview stores records inside `_webDb` maps, which can be bypassed or populated for mock reviews.

### B. Interactive Dashboard
- **Dynamic Ledger Statistics:** Shows total balance, total income, and total expenses formatted in real-time according to preferences.
- **Daily Spending Chart (CustomPainter):**
  - Custom drawing of weekly expenditure bars.
  - Dynamic scaling relative to peak weekly spending.
  - Interactive tooltip overlays displaying raw values upon tap.
- **Category Donut Breakdown (CustomPainter):**
  - Renders a multi-colored sector donut chart representing percentage weights per category.
  - Integrates a side legend showing total spent and category percentages.

### C. Passcode Security Gate
- Prior to opening the **Income** panel or view, the user must pass a passcode authentication check.
- Toggle, creation, and disabling (requires current passcode confirmation) are accessible via **Settings**.

### D. Settings & Category Manager
- **Profile:** Manage active display name.
- **Change Password:** Modal bottom sheet supporting verification of current passwords and updating credentials.
- **Preferences:** Dynamic switches for primary currencies (`USD`, `EUR`, `IQD`) and app themes (`Light`, `Dark`, `System Default`).
- **Category Manager:** Permits building custom categories that instantly load inside adding/editing forms. Deletion of built-in categories is programmatically blocked.
- **Category Icon Picker:** Allows users to pick an icon from a curated horizontal scroll list of 18 utility icons (e.g. food, shopping, travel, cash, tech) during custom category creation.
- **JSON Backup:** Serializes database tables into a JSON payload. Users can copy it to clipboard or import it via paste to restore transactions.

### E. Custom Category Picker Grid
- Replaces standard dropdown boxes with a bottom sheet modal grid displaying all custom and system categories with their corresponding Material Icons. Selected items display with a glowing outline and active coloring.

### F. Performance & Database Optimization Engine
- **v2 Database Migration & Indexing:** Foreign key & filtering indexes (`idx_expenses_user_date`, `idx_expenses_user_cat`, `idx_income_user_date`, `idx_categories_user`).
- **High-Throughput Pragmas:** Runs `PRAGMA journal_mode=WAL` and `PRAGMA synchronous=NORMAL` on connection open.
- **Pure SQL Aggregations:** Computes totals, daily bars, and donut charts via SQL `SUM` and `GROUP BY` (`getCategoryTotals`, `getDailyExpenseTotals`, `getDashboardTotals`).
- **Paginated Log Engine:** `MoneyLogScreen` uses SQL `LIMIT`/`OFFSET` queries with `fetchLogPage` and a 300ms search input debouncer.
- **Bounded Boot Loading:** `fetchAll` loads categories and dashboard totals only on startup — no unbounded row preloading.
- **Batched Operations:** Seeding and JSON restore (`importBackupData`) execute via SQLite `Batch` API.

---

## 4. Key Directory Structure

```text
mobile/
├── assets/
│   └── logo.png              # App Brand Logo Image
├── lib/
│   ├── main.dart             # App Bootstrapper & Providers Binder
│   ├── models/               # Data structures
│   ├── providers/            # State Controllers (Auth, Transactions, Lock, Settings)
│   ├── screens/              # UI Screens (Dashboard, Expenses, Income, Log, Settings)
│   ├── services/             # DatabaseHelper (SQLite FFI operations)
│   └── widgets/              # Reusable UI Widgets (Category Badge, Custom Charts)
├── pubspec.yaml              # Package dependencies & Asset paths
└── DOCUMENTATION.md          # Project Technical Documentation
```
