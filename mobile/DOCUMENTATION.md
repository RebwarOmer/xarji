# Xarji Mobile — Technical Architecture & Codebase Documentation

> **Version**: 1.0.0+1  
> **Platform**: Flutter (Android, iOS, Linux, Windows, macOS, Web)  
> **State Management**: Provider (`provider ^6.1.2`)  
> **Local Database**: SQLite (`sqflite ^2.4.1`, `sqflite_common_ffi ^2.3.4+1`)  
> **Primary Font**: Rudaw (`assets/rudawregular2.ttf`)  

---

## Table of Contents

1. [Executive Summary & Purpose](#1-executive-summary--purpose)
2. [Graphify Knowledge Graph Analysis](#2-graphify-knowledge-graph-analysis)
3. [Ponytail Minimalist Design & Engineering Principles](#3-ponytail-minimalist-design--engineering-principles)
4. [Technology Stack & Dependency Matrix](#4-technology-stack--dependency-matrix)
5. [Database Architecture & Data Layer (`database_helper.dart`)](#5-database-architecture--data-layer-database_helperdart)
   - [5.1 Entity Relationship Diagram & Tables](#51-entity-relationship-diagram--tables)
   - [5.2 Indexing & Performance Optimizations](#52-indexing--performance-optimizations)
   - [5.3 Cross-Platform Web & Desktop Storage Strategy](#53-cross-platform-web--desktop-storage-strategy)
6. [State Management Architecture (`lib/providers/`)](#6-state-management-architecture-libproviders)
   - [6.1 AuthProvider](#61-authprovider)
   - [6.2 TransactionProvider](#62-transactionprovider)
   - [6.3 LockProvider](#63-lockprovider)
   - [6.4 SettingsProvider](#64-settingsprovider)
   - [6.5 DebtProvider](#65-debtprovider)
7. [Screen Specifications & UI Layouts (`lib/screens/`)](#7-screen-specifications--ui-layouts-libscreens)
   - [7.1 LoginScreen](#71-loginscreen)
   - [7.2 MainNavigation](#72-mainnavigation)
   - [7.3 DashboardScreen](#73-dashboardscreen)
   - [7.4 ExpensesScreen](#74-expensesscreen)
   - [7.5 IncomeScreen](#75-incomescreen)
   - [7.6 MoneyLogScreen](#76-moneylogscreen)
   - [7.7 QerzScreen (Debts & Loans)](#77-qerzscreen-debts--loans)
   - [7.8 SettingsScreen](#78-settingsscreen)
8. [Custom Visual Components & Design System (`lib/widgets/`)](#8-custom-visual-components--design-system-libwidgets)
   - [8.1 Custom Painters (`custom_charts.dart`)](#81-custom-painters-custom_chartsdart)
   - [8.2 Category Badges (`category_badge.dart`)](#82-category-badges-category_badgedart)
   - [8.3 Theme Color Palettes](#83-theme-color-palettes)
9. [Localization Engine (`lib/utils/l10n.dart`)](#9-localization-engine-libutilsl10ndart)
10. [Security System & Income Locking Mechanism](#10-security-system--income-locking-mechanism)
11. [Debt & Repayment Engine](#11-debt--repayment-engine)
12. [Flutter Driver User Journey Testing Guide](#12-flutter-driver-user-journey-testing-guide)
13. [Build, Execution & Platform Deployment](#13-build-execution--platform-deployment)

---

## 1. Executive Summary & Purpose

**Xarji Mobile** is an offline-first, cross-platform personal finance management application engineered with Flutter. It enables users to record, categorize, analyze, and lock income, track expenses, log debt repayments, and inspect detailed balance analytics across multiple currencies (IQD, USD, EUR) and languages (Central Kurdish / Sorani, English, Arabic).

### Key Features
- **Offline-First SQLite Engine**: Complete local data privacy with optional JSON backup/restore.
- **Income Passcode Protection**: Security PIN barrier for sensitive earnings screens.
- **Debt & Loan Tracking (`Qerz & Deynek`)**: Complete ledger for money owed vs money receivable with linked expense payments.
- **Custom Canvas Analytics**: Native custom painters for interactive donut breakdowns and weekly trend charts without heavy third-party plotting dependencies.
- **Multi-Language Support**: Full localization in Kurdish Sorani (`ckb`), English (`en`), and Arabic (`ar`).

---

## 2. Graphify Knowledge Graph Analysis

Analyzing the codebase structure via the **Graphify** knowledge engine surfaces core abstraction entities and cross-module bridges:

```mermaid
graph TD
    User["User (God Node)"] --> Expenses["Expense Model"]
    User --> Income["Income Model"]
    User --> Locks["IncomeLock Model"]
    User --> Debts["Debt Model"]
    
    Expenses --> Categories["Category Model"]
    Debts --> DebtPayments["Debt Payment Model"]
    DebtPayments -. Linked Expense .-> Expenses
    
    subgraph "Core Domain Entities"
        User
        Income
        Expenses
        Locks
        Debts
    end
```

### Graph Metrics & Centrality
- **God Nodes**: `User` (21 edges), `Income` (20 edges), `Expense` (19 edges), `IncomeLock` (12 edges), `Debt` (10 edges).
- **Cross-Community Bridges**:
  - `User`: Connects Authentication (`AuthProvider`) to Database Persistence (`DatabaseHelper`) and UI Screens.
  - `Expense`: Bridges Financial Calculations (`TransactionProvider`), Custom Categories, and Repayment Logs (`DebtProvider`).
  - `Income`: Links Passcode Security (`LockProvider`) with Income Management Screens.

---

## 3. Ponytail Minimalist Design & Engineering Principles

The codebase adheres strictly to the **Ponytail** senior-developer methodology: *The best code is the code never written.*

1. **Native Platform Features First**:
   - Uses Flutter's native `CustomPainter` API for graphs (`custom_charts.dart`) instead of heavy chart libraries.
   - Reuses standard `ChangeNotifier` / `Provider` for state management without complex boilerplate state machines.
2. **Minimalist SQLite Schema**:
   - Zero ORM abstractions; direct SQL execution with batching and transaction support via `DatabaseHelper`.
   - Indexed database reads for $O(\log N)$ date/category range queries.
3. **Lazy Execution & Cash Maintenance**:
   - Calculations (e.g., daily average, active days, breakdown by category) are computed in memory over single-pass database queries.

---

## 4. Technology Stack & Dependency Matrix

| Category | Dependency / Asset | Version / Path | Purpose |
|---|---|---|---|
| **Core Framework** | Flutter SDK | `^3.7.0` | Cross-platform UI toolkit |
| **State Management** | `provider` | `^6.1.2` | Reactive dependency injection & state notification |
| **Mobile Database** | `sqflite` | `^2.4.1` | Native SQLite driver for iOS & Android |
| **Desktop Database** | `sqflite_common_ffi` | `^2.3.4+1` | FFI bindings for Linux, macOS, and Windows |
| **Desktop Support** | `sqlite3_flutter_libs` | `^0.5.25` | Native SQLite binaries for desktop bundles |
| **Date Formatting** | `intl` | `^0.20.3` | Date parsing, locale-aware formatting, and number formatting |
| **App Icons** | `flutter_launcher_icons` | `^0.14.3` | Automated app icon generation from `assets/logo.png` |
| **Typography** | Rudaw | `assets/rudawregular2.ttf` | Custom Kurdish-compatible typeface (`Rudaw`) |

---

## 5. Database Architecture & Data Layer (`database_helper.dart`)

### 5.1 Entity Relationship Diagram & Tables

```mermaid
erDiagram
    USERS ||--o{ EXPENSES : "records"
    USERS ||--o{ INCOME : "earns"
    USERS ||--o| LOCKS : "secures"
    USERS ||--o{ CATEGORIES : "defines"
    USERS ||--o{ DEBTS : "tracks"
    DEBTS ||--o{ DEBT_PAYMENTS : "logs"
    EXPENSES ||--o| DEBT_PAYMENTS : "linked_to"

    USERS {
        int id PK
        string name
        string password
    }

    EXPENSES {
        int id PK
        int user_id FK
        string item_name
        real amount
        string category
        string note
        string spent_on
    }

    INCOME {
        int id PK
        int user_id FK
        string source
        real amount
        string note
        string received_on
    }

    LOCKS {
        int id PK
        int user_id FK
        string passcode
        int is_locked
    }

    CATEGORIES {
        int id PK
        int user_id FK
        string name
        string key
        int icon_code
    }

    DEBTS {
        int id PK
        int user_id FK
        string type
        string name
        real total_amount
        real remaining_balance
        real monthly_amount
        string next_due_date
        string note
        string created_at
        int is_paid_off
    }

    DEBT_PAYMENTS {
        int id PK
        int debt_id FK
        real amount
        string paid_on
        int linked_expense_id FK
    }
```

### 5.2 Indexing & Performance Optimizations

To ensure instant rendering across tens of thousands of transaction records, the database applies SQLite WAL journal mode and specific compound indexes:

```sql
PRAGMA journal_mode = WAL;
PRAGMA synchronous = NORMAL;

-- Indexes for instant transaction filtering
CREATE INDEX IF NOT EXISTS idx_expenses_user_date ON expenses(user_id, spent_on);
CREATE INDEX IF NOT EXISTS idx_expenses_user_cat ON expenses(user_id, category);
CREATE INDEX IF NOT EXISTS idx_income_user_date ON income(user_id, received_on);
CREATE INDEX IF NOT EXISTS idx_categories_user ON categories(user_id);
CREATE INDEX IF NOT EXISTS idx_debts_user_type ON debts(user_id, type);
CREATE INDEX IF NOT EXISTS idx_debt_payments_debt ON debt_payments(debt_id);
```

### 5.3 Cross-Platform Web & Desktop Storage Strategy

- **Linux / Windows / macOS Desktop**: Automatically initializes SQLite FFI via `sqfliteFfiInit()` and assigns `databaseFactory = databaseFactoryFfi`.
- **Web Platform**: Uses an in-memory database store synced automatically with `window.localStorage['xarji_web_db']`.

---

## 6. State Management Architecture (`lib/providers/`)

```mermaid
graph LR
    subgraph UI Layer
        LoginScreen
        DashboardScreen
        ExpensesScreen
        IncomeScreen
        QerzScreen
        SettingsScreen
    end

    subgraph Providers
        AuthProvider
        TransactionProvider
        LockProvider
        SettingsProvider
        DebtProvider
    end

    subgraph Data Layer
        DatabaseHelper
    end

    LoginScreen --> AuthProvider
    DashboardScreen --> TransactionProvider
    ExpensesScreen --> TransactionProvider
    IncomeScreen --> LockProvider
    QerzScreen --> DebtProvider
    SettingsScreen --> SettingsProvider

    AuthProvider --> DatabaseHelper
    TransactionProvider --> DatabaseHelper
    LockProvider --> DatabaseHelper
    SettingsProvider --> DatabaseHelper
    DebtProvider --> DatabaseHelper
```

### 6.1 AuthProvider
- **State**: `_currentUser`, `_isLoading`.
- **Methods**: `register()`, `login()`, `updateProfileName()`, `updatePassword()`, `logout()`.

### 6.2 TransactionProvider
- **State**: `_expenses`, `_income`, `_categories`, `_totals`, `_isFetching`.
- **Methods**: `fetchExpenses()`, `fetchIncome()`, `addExpense()`, `updateExpense()`, `deleteExpense()`, `addIncome()`, `updateIncome()`, `deleteIncome()`, `addCategory()`, `fetchTotals()`.

### 6.3 LockProvider
- **State**: `_lockEnabled`, `_locked`, `_savedPasscode`.
- **Methods**: `init()`, `setLock()`, `verifyAndUnlock()`, `changeLock()`, `disableLock()`, `lock()`.

### 6.4 SettingsProvider
- **State**: `_themeMode` (Light/Dark/System), `_currency` (`IQD`, `USD`, `EUR`), `_language` (`ku`, `en`, `ar`).
- **Methods**: `setThemeMode()`, `setCurrency()`, `setLanguage()`, `formatMoney()`.

### 6.5 DebtProvider
- **State**: `_debts`, `_summary` (`totalDebt`, `totalFinance`, `totalRemaining`, `upcomingCount`), `_isLoading`.
- **Methods**: `fetchDebts()`, `fetchSummary()`, `addDebt()`, `updateDebt()`, `deleteDebt()`, `logPayment()`.

---

## 7. Screen Specifications & UI Layouts (`lib/screens/`)

### 7.1 LoginScreen
- **Path**: `lib/screens/login_screen.dart`
- **Function**: Handles authentication with tab switches for Sign In and Register. Displays branded logo (`assets/logo.png`) and validation messages.

### 7.2 MainNavigation
- **Path**: `lib/screens/main_navigation.dart`
- **Function**: Bottom navigation bar controller routing between Dashboard, Expenses, Income, Money Log, Debts (Qerz), and Settings.

### 7.3 DashboardScreen
- **Path**: `lib/screens/dashboard_screen.dart`
- **Function**: Primary financial dashboard displaying KPI cards (Total Balance, Total Income, Total Expenses, Active Debts), spending donut charts (`SpendingDonut`), weekly trend bars (`SpendingBars`), and top expensive purchases.

### 7.4 ExpensesScreen
- **Path**: `lib/screens/expenses_screen.dart`
- **Function**: Detailed expense log with date range selectors (This Week, This Month, Custom Range), category badges, live search bar, and add/edit modals.

### 7.5 IncomeScreen
- **Path**: `lib/screens/income_screen.dart`
- **Function**: Earnings tracking screen integrated with `LockProvider`. If passcode protection is enabled, renders a PIN input barrier.

### 7.6 MoneyLogScreen
- **Path**: `lib/screens/money_log_screen.dart`
- **Function**: Chronological audit ledger showing combined income & expense transactions with search and export capabilities.

### 7.7 QerzScreen (Debts & Loans)
- **Path**: `lib/screens/qerz_screen.dart`
- **Function**: Dedicated debt management screen for tracking money owed (`Deynek` / debt) vs money receivable (`Qerz` / loan). Supports partial payments and remaining balance progress bars.

### 7.8 SettingsScreen
- **Path**: `lib/screens/settings_screen.dart`
- **Function**: App preferences portal for theme selection, language toggling, currency configuration, PIN security setup, custom category creation, and JSON backup/restore.

---

## 8. Custom Visual Components & Design System (`lib/widgets/`)

### 8.1 Custom Painters (`custom_charts.dart`)
Instead of external plotting dependencies, the app renders analytics via Flutter's `CustomPainter`:

- `SpendingDonut`: Canvas donut chart displaying relative spending across categories with animated sweep angles.
- `SpendingBars`: Interactive vertical bar chart rendering weekly or monthly spending trends.

### 8.2 Category Badges (`category_badge.dart`)
Renders consistent category icons and color-coded pills for categories such as Food & Dining, Transportation, Utilities, Shopping, Entertainment, Health, and Debt Payments.

### 8.3 Theme Color Palettes

| Theme Element | Light Mode (`ThemeData.light`) | Dark Mode (`ThemeData.dark`) |
|---|---|---|
| **Primary Accent** | `#1E293B` (Slate 800) | `#B8F4D2` (Mint Green) |
| **Secondary Accent** | `#10B981` (Emerald Green) | `#FF947A` (Coral Pink) |
| **Scaffold Background** | `#F1F5F9` (Light Slate) | `#0D1321` (Deep Navy) |
| **Card / Surface** | `#FFFFFF` (White) | `#111A2B` (Navy Surface) |
| **Dividers & Borders** | `#E2E8F0` (Border Slate) | `#1E293B` (Dark Slate) |

---

## 9. Localization Engine (`lib/utils/l10n.dart`)

The application supports Central Kurdish (`ku` / Sorani), English (`en`), and Arabic (`ar`). Translations are accessed reactively via helper methods:

```dart
String text = L10n.of(context).tr('dashboard');
```

---

## 10. Security System & Income Locking Mechanism

Sensitive earnings data can be protected behind a 6-digit security passcode managed by `LockProvider`:

```mermaid
stateDiagram-v2
    [*] --> LockDisabled : No Passcode Configured
    [*] --> LockedState : Passcode Configured
    
    LockedState --> UnlockedState : Enter Correct PIN
    LockedState --> LockedState : Enter Incorrect PIN
    UnlockedState --> LockedState : Manual Lock / App Background
    
    LockDisabled --> LockedState : User Configures PIN
    UnlockedState --> LockDisabled : User Disables PIN
```

---

## 11. Debt & Repayment Engine

The debt engine separates debts into two types:
1. **Debt (`Deynek`)**: Money the user owes to others.
2. **Loan (`Qerz`)**: Money others owe to the user.

When a payment is logged via `DebtProvider.logPayment()`, the system:
1. Updates `remaining_balance` in table `debts`.
2. Inserts a row in table `debt_payments`.
3. Auto-creates an expense entry under category `debt_payment` in table `expenses`.
4. Triggers invalidation across `TransactionProvider` caches.

---

## 12. Flutter Driver User Journey Testing Guide

User journey tests validate core application paths using `package:test` (avoiding `package:flutter_test` imports per driver requirements).

### Standard Test Structure (`integration_test/app_test.dart`)

```dart
import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

void main() {
  group('Xarji User Journey Tests', () {
    late FlutterDriver driver;

    setUpAll(() async {
      driver = await FlutterDriver.connect();
    });

    tearDownAll(() async {
      await driver.close();
    });

    test('Complete Login and Expense Creation Journey', () async {
      // 1. Enter username and password
      final usernameFinder = find.byValueKey('username_field');
      final passwordFinder = find.byValueKey('password_field');
      final loginBtnFinder = find.byValueKey('login_button');

      await driver.tap(usernameFinder);
      await driver.enterText('testuser');
      await driver.tap(passwordFinder);
      await driver.enterText('password123');
      await driver.tap(loginBtnFinder);

      // 2. Navigate to Expenses and Add Expense
      final expensesTabFinder = find.byValueKey('expenses_tab');
      await driver.tap(expensesTabFinder);

      final addExpenseBtnFinder = find.byValueKey('add_expense_button');
      await driver.tap(addExpenseBtnFinder);

      final itemNameFinder = find.byValueKey('expense_item_name');
      final amountFinder = find.byValueKey('expense_amount');
      final saveBtnFinder = find.byValueKey('save_expense_button');

      await driver.tap(itemNameFinder);
      await driver.enterText('Coffee');
      await driver.tap(amountFinder);
      await driver.enterText('3000');
      await driver.tap(saveBtnFinder);

      // 3. Verify Expense Appears in List
      final addedItemFinder = find.text('Coffee');
      await driver.waitFor(addedItemFinder);
    });
  });
}
```

### Running Driver Tests
```bash
cd mobile
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart
```

---

## 13. Build, Execution & Platform Deployment

### Prerequisites
- Flutter SDK `^3.7.0`
- Dart SDK `^3.7.0`

### 1. Install Dependencies
```bash
cd mobile
flutter pub get
```

### 2. Format Code & Analyze
```bash
flutter format lib/
flutter analyze
```

### 3. Run Locally

#### Mobile (Android / iOS)
```bash
flutter run -d android
flutter run -d ios
```

#### Desktop (Linux / Windows / macOS)
```bash
flutter run -d linux
flutter run -d windows
flutter run -d macos
```

### 4. Build Release Bundles

#### Android APK
```bash
flutter build apk --release
```

#### Linux Executable
```bash
flutter build linux --release
```

---
*Documentation compiled automatically for Xarji Mobile.*
