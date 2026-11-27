<div align="center">

<table>
  <tr>
    <td align="center" width="50%">
      <a href="screenshots/mockups/cinematic-app-icon.png"><img src="screenshots/mockups/cinematic-app-icon.png" width="420" alt="أيقونة الجبري ERP ثلاثية الأبعاد على قاعدة حجرية / 3D Algabri ERP app icon on stone" /></a>
      <br /><strong>أيقونة الجبري ERP</strong><br />Algabri ERP App Icon
    </td>
    <td align="center" width="50%">
      <a href="screenshots/mockups/cinematic-phone.png"><img src="screenshots/mockups/cinematic-phone.png" width="420" alt="شعار الجبري ERP على هاتف بإضاءة سينمائية / Algabri ERP logo on a cinematically lit phone" /></a>
      <br /><strong>الجبري ERP على الهاتف</strong><br />Algabri ERP on Mobile
    </td>
  </tr>
</table>

# 🏛️ Algabri ERP — الجبري للمحاسبة وإدارة الأعمال

### **Smart Accounting. Better Business. • محاسبة ذكية، أعمال أفضل.**

> **An enterprise-grade, offline-first Accounting, Finance, Inventory & ERP platform engineered with Flutter & SQLite.**  
> **منصة متكاملة للمحاسبة والإدارة المالية والمخزون وتعدد المؤسسات، مصممة بمعايير هندسية ومحاسبية صارمة وتعمل محلياً بالكامل (Offline-First).**

<p>
  <img src="https://img.shields.io/badge/Flutter-3.50%2B-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.6%2B-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/SQLite-30%20Tables%20%7C%20V4-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite" />
  <img src="https://img.shields.io/badge/Material%203-Light%20%26%20Dark-10B981?style=for-the-badge" alt="Material 3" />
  <img src="https://img.shields.io/badge/Tests-142%20Passing-059669?style=for-the-badge" alt="Tests" />
</p>

[🇸🇦 العربية](#-العربية) • [🇬🇧 English](#-english) • [موكابات التطبيق](#app-mockups) • [معرض الشاشات](screenshots/README.md) • [🎨 Design System](#-design-system--نظام-التصميم) • [🛡️ Engineering Guarantees](#️-engineering--accounting-guarantees) • [📂 Architecture](#-architecture--هيكلية-المشروع) • [⚡ Setup](#-getting-started--التثبيت-والتشغيل)

</div>

---

<a name="app-mockups"></a>

## موكابات التطبيق / App Mockups

<table>
  <tr>
    <td align="center" width="50%">
      <a href="screenshots/mockups/financial-reports.png"><img src="screenshots/mockups/financial-reports.png" width="420" alt="موكاب التقارير والقوائم المالية / Financial Reports Mockup" /></a>
      <br /><strong>التقارير والقوائم المالية</strong><br />Financial Reports
    </td>
    <td align="center" width="50%">
      <a href="screenshots/mockups/dashboard.png"><img src="screenshots/mockups/dashboard.png" width="420" alt="موكاب لوحة التحكم والملخص المالي / Dashboard Mockup" /></a>
      <br /><strong>لوحة التحكم والملخص المالي</strong><br />Dashboard
    </td>
  </tr>
</table>

## شاشات التطبيق / Android Screenshots

<table>
  <tr>
    <td align="center" width="33%">
      <a href="screenshots/android/reports-overview.jpg"><img src="screenshots/android/reports-overview.jpg" width="180" alt="التقارير والقوائم المالية / Financial Reports" /></a>
      <br /><strong>التقارير المالية</strong><br />Financial Reports
    </td>
    <td align="center" width="33%">
      <a href="screenshots/android/accounts-tree.jpg"><img src="screenshots/android/accounts-tree.jpg" width="180" alt="شجرة الحسابات / Chart of Accounts" /></a>
      <br /><strong>شجرة الحسابات</strong><br />Chart of Accounts
    </td>
    <td align="center" width="33%">
      <a href="screenshots/android/dashboard.jpg"><img src="screenshots/android/dashboard.jpg" width="180" alt="لوحة التحكم والملخص المالي / Dashboard" /></a>
      <br /><strong>لوحة التحكم</strong><br />Dashboard
    </td>
  </tr>
</table>

[معرض شاشات التطبيق مع الشرح العربي](screenshots/README.md) · [نسخة Android التجريبية / Android Beta](https://github.com/AhmedAljbry/Algabri-ERP/releases/tag/v1.0.0-beta.1)

---

<a name="-العربية"></a>
## 🇸🇦 العربية — نظرة تنفيذية شاملة

**الجبري للمحاسبة وإدارة الأعمال (Algabri ERP)** هو نظام محاسبي وإداري متكامل موجه للشركات والمؤسسات التجارية والخدمية. صُمم التطبيق ليعمل **محلياً بالكامل بدون الحاجة إلى خوادم سحابية أو اتصال بالإنترنت (Offline-First)**، مع ضمان أعلى درجات الدقة المحاسبية والأمان المالي.

### 🎯 لماذا Algabri ERP؟
| الركيزة | الوصف |
|---|---|
| **🔒 سيادة وأمان البيانات** | جميع البيانات مخزنة محلياً في قاعدة بيانات SQLite على جهازك، مع مصادقة مشفرة بـ `SHA-256` ونسخ احتياطي موثق. |
| **⚖️ صرامة القيد المزدوج** | لا يُرحّل أي قيد أو فاتورة أو سند إلا بعد التحقق الإلزامي من توازن المدين والدائن في العملة الأساسية. |
| **🏢 تعدد المؤسسات المستقلة** | إدارة عدة شركات من تطبيق واحد مع عزل كامل للبيانات وتخصيص الشعار والترويسة والرقم الضريبي لكل مؤسسة. |
| **💎 تجربة FinTech عصرية** | واجهة Material 3 احترافية تدعم الوضع الفاتح والليلي، العربية (RTL) والإنجليزية (LTR)، وأرقاماً جدولية واضحة. |

### 🚀 الوحدات الأساسية في النظام
- **المحاسبة العامة:** دليل حسابات هرمي من 4 مستويات (أصول، خصوم، حقوق ملكية، إيرادات، مصروفات)، أرصدة افتتاحية، قيود يومية، وإقفال الفترات المالية.
- **المبيعات والمشتريات:** فواتير مبيعات ومشتريات مع الضرائب والخصومات، إدارة العملاء والموردين، كشوفات الحسابات، وسندات القبض والصرف المرتبطة بالفواتير.
- **إدارة المخزون والمستودعات:** تصنيفات الأصناف، وحدات القياس، مستودعات متعددة، أذونات الوارد والصادر والتحويل، الجرد الفعلي، وتقييم المخزون بالمتوسط المرجح.
- **النقدية والبنوك والعملات:** إدارة الخزائن والحسابات البنكية، التحويلات النقدية، المطابقة البنكية، أسعار الصرف، وفروق العملات المحققة.
- **التقارير المالية ومحرك PDF:** ميزان المراجعة، الأستاذ العام، قائمة الدخل، الميزانية العمومية، حركة النقدية والبنوك، و12 تقريراً مخزنياً مع تصدير PDF احترافي باللغة العربية.
- **الأمان والنسخ الاحتياطي:** قفل التطبيق برمز PIN، رموز استعادة محلية (`ALGABRI-XXXX-XXXX`)، سجل تدقيق شامل (`Audit Trail`)، ونسخ احتياطي واستعادة آمنة مع فحص `SHA-256`.

---

<a name="-english"></a>
## 🇬🇧 English — Executive Overview

**Algabri ERP** is a commercial-grade, offline-first Accounting, Finance, Inventory, and ERP platform built with Flutter. Engineered for reliability, auditability, and speed, it pairs strict **double-entry bookkeeping** and **fixed-point monetary arithmetic** with a refined Material 3 interface supporting Light Mode, Dark Mode, Arabic (RTL), and English (LTR).

### 🌟 Enterprise Module Matrix

| Domain | Capabilities | Status |
|---|---|---:|
| **Multi-Organization** | Independent entities, custom PDF logos/headers/tax IDs, strict foreign-key tenant isolation | **Production Ready** |
| **General Ledger** | 4-level Chart of Accounts, fiscal periods, opening balances, balanced double-entry journals | **Production Ready** |
| **Invoicing & Parties** | Sales & purchase invoices, tax/discounts, customers & suppliers, aging & statements | **Production Ready** |
| **Cash & Banking** | Cash registers, bank accounts, inter-account transfers, bank reconciliation, multi-currency FX | **Production Ready** |
| **Inventory & WMS** | Items, categories, UoM, multi-warehouse stock movements, stocktaking, weighted average costing | **Production Ready** |
| **Financial Reports** | Trial Balance, General Ledger, Income Statement, Balance Sheet, Cash Flow, 12 Stock Reports | **Production Ready** |
| **PDF Engine** | Native Arabic RTL PDF generation (`NotoNaskhArabic` / `Tahoma`) & responsive HTML print views | **Production Ready** |
| **Security & Backup** | Salted SHA-256 auth, offline recovery (`ALGABRI-XXXX-XXXX`), PIN lock, audit trail, SHA-256 backups | **Production Ready** |
| **Design System** | Material 3 Light/Dark themes, `AppBranding`, `FinancialColors`, tabular figures, responsive layouts | **Production Ready** |

---

<a name="-design-system--نظام-التصميم"></a>
## 🎨 Design System / نظام التصميم

Centralized in `lib/core/theme/` (`AppBranding`, `AppColors`, `FinancialColors`, `AppTypography`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppTheme`):

| Token Group | Light Theme | Dark Theme | Semantic Role |
|---|---|---|---|
| **Primary Navy** | `#0F172A` | `#0F172A` | Brand Anchor & Splash Identity |
| **Primary Action** | `#2563EB` | `#60A5FA` | Interactive Actions & Highlights |
| **Accent Emerald** | `#10B981` | `#34D399` | Growth, Revenue & Positive Indicators |
| **Canvas / Background** | `#F8FAFC` | `#020617` | Application Scaffold Canvas |
| **Surface / Card** | `#FFFFFF` | `#0F172A` / `#1E293B` | Cards, Sheets & Elevated Panels |
| **Primary Text** | `#1E293B` | `#F8FAFC` | High-Contrast Headings & Figures |
| **Secondary Text** | `#64748B` | `#94A3B8` | Labels, Captions & Subtitles |
| **Profit / Expense** | `#059669` / `#DC2626` | `#34D399` / `#F87171` | Paired with Icons & Labels (`StatusBadge`) |

---

<a name="️-engineering--accounting-guarantees"></a>
## 🛡️ Engineering & Accounting Guarantees

- **Zero Floating-Point Drift (Fixed-Point Minor Units):** All monetary balances and ledger amounts are stored and computed as scaled 64-bit integers (`INTEGER`), eliminating `REAL`/`FLOAT` rounding errors.
- **Atomic Double-Entry Enforcement:** Every journal, invoice, and voucher enforces `SUM(debit) == SUM(credit)` in the organization's base currency before posting.
- **WAL-Safe Offline Backups:** Database backups execute `PRAGMA wal_checkpoint(FULL)` prior to snapshotting, attach a JSON manifest with record counts, and verify integrity via pure-Dart `SHA-256` checksums.
- **Adaptive & Accessible UI:** Every financial status combines color, icon, and text label; all balances use `FontFeature.tabularFigures()` for crisp vertical alignment.

---

<a name="-architecture--هيكلية-المشروع"></a>
## 📂 Architecture / هيكلية المشروع

```text
Algbri ERP/
├── android/                 # Android config, Adaptive Icons, Built-in Kotlin (AGP 9.3.1, Gradle 9.5.0)
├── assets/                  # Offline Arabic fonts (NotoNaskhArabic, Tahoma) & Algabri brand icon
├── lib/
│   ├── core/
│   │   ├── constants/       # SQLite schema contract (30 tables, fixed-point scale factors)
│   │   ├── database/        # DatabaseHelper & versioned migrations (V1 -> V4)
│   │   ├── localization/    # Bilingual Arabic/English dictionary (AppStrings)
│   │   ├── services/        # Native Android FileProvider share & document services
│   │   ├── theme/           # Algabri Material 3 Design System & persistent Theme/Locale controller
│   │   ├── utils/           # Currency & minor-unit formatters
│   │   └── widgets/         # Reusable FinTech UI kit (AppCard, FinancialKpiCard, StatusBadge, AlgabriLogo)
│   ├── features/            # Feature-first modular architecture (12 ERP modules)
│   │   ├── accounts/        # Chart of accounts, cash/bank & transfers
│   │   ├── auth/            # Splash, login, first-time setup & offline recovery
│   │   ├── dashboard/       # Executive KPIs, quick actions, recent entries & adaptive nav rail/bar
│   │   ├── exchange_rates/  # Multi-currency exchange rates & converter
│   │   ├── fixed_assets/    # Fixed assets registry
│   │   ├── inventory/       # Items, categories, units, warehouses, stocktaking & 12 reports
│   │   ├── invoices/        # Sales & purchase invoicing
│   │   ├── journal/         # Double-entry manual journal entries
│   │   ├── opening_balances/# Fiscal opening balances
│   │   ├── organizations/   # Multi-tenant company & document branding management
│   │   ├── parties/         # Customers & suppliers directory
│   │   ├── payments/        # Receipt & payment vouchers with invoice allocation
│   │   ├── reports/         # Financial statements, audit log & Arabic PDF engine
│   │   └── settings/        # Appearance, security, PIN lock, fiscal periods & backup/restore
│   └── main.dart            # Application bootstrap, theme/locale listener & app-lock lifecycle
├── test/                    # 142 automated unit, database, PDF, and widget tests
└── pubspec.yaml             # Dependencies & bundled offline assets
```

---

<a name="-getting-started--التثبيت-والتشغيل"></a>
## ⚡ Getting Started / التثبيت والتشغيل

### Prerequisites / المتطلبات
- **Flutter SDK:** `3.50.1+` (Stable)
- **Android Toolchain:** Android SDK API 36 • Gradle `9.5.0` • AGP `9.3.1` • JDK `17`

### Commands / الأوامر

```bash
# 1. Clone the repository
git clone https://github.com/AhmedAljbry/Algabri-ERP.git
cd Algabri-ERP

# 2. Install packages
flutter pub get

# 3. Static analysis (0 errors, 0 warnings)
flutter analyze

# 4. Run all 142 automated tests
flutter test

# 5. Launch on connected device or emulator
flutter run

# 6. Build a release-mode APK for local testing
flutter build apk --release
```

> Release APK output: `build/app/outputs/flutter-apk/app-release.apk`

---

## 🔒 Security & Repository Hygiene
- Build outputs (`build/`, `android/build/`, `.dart_tool/`) are excluded.
- Active databases (`*.db`, `*.sqlite`), backups (`*.bak`, `*.backup`), keystores (`*.jks`), and `.env` files are strictly excluded.

## 📄 License / الترخيص
This project is proprietary software developed for commercial and enterprise accounting operations. Please contact the repository owner for licensing terms, commercial rights, and permissions.

---

<div align="center">

**تم التطوير من قبل Eng. Ahmed Algabri**  
**Developed by Eng. Ahmed Algabri**

</div>
