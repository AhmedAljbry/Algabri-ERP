<div align="center">

# 🏛️ Algabri ERP — الجبري للمحاسبة وإدارة الأعمال

**Smart Accounting. Better Business. • محاسبة ذكية، أعمال أفضل.**

*An enterprise-grade, offline-first Accounting, Finance, Inventory & ERP platform built with Flutter & SQLite.*  
*منصة متكاملة للمحاسبة والإدارة المالية والمخزون وتعدد المؤسسات، مصممة بمعايير احترافية وتعمل محلياً بالكامل (Offline-First).*

[![Flutter](https://img.shields.io/badge/Flutter-3.50%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.6%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Database](https://img.shields.io/badge/SQLite-Offline--First-003B57?logo=sqlite&logoColor=white)](https://www.sqlite.org)
[![Design](https://img.shields.io/badge/Material%203-Light%20%26%20Dark-10B981)](#)
[![Tests](https://img.shields.io/badge/Automated%20Tests-142%20Passing-059669)](#)

[العربية](#-العربية) • [English](#-english) • [Architecture](#-architecture--هيكلية-المشروع) • [Getting Started](#-getting-started--التثبيت-والتشغيل)

</div>

---

<p align="center">
  <img src="screenshots/dashboard.jpg" alt="Algabri ERP Dashboard" width="48%" />
  <img src="screenshots/accounting.jpg" alt="Algabri ERP Accounting" width="48%" />
</p>

---

<a name="-العربية"></a>
## 🇸🇦 العربية

### 📖 نبذة عن المنصة
**الجبري للمحاسبة وإدارة الأعمال (Algabri ERP)** هو نظام محاسبي وإداري متكامل موجه للشركات والمؤسسات الصغيرة والمتوسطة. يجمع النظام بين **الصرامة المحاسبية** (القيد المزدوج، الدقة الرقمية بنظام الوحدات الصغرى، وعزل بيانات المؤسسات) وبين **تجربة مستخدم عصرية** تدعم الوضعين الفاتح والليلي (Light & Dark Mode) واللغتين العربية والإنجليزية.

يعمل التطبيق **محلياً بالكامل بدون الحاجة إلى اتصال بالإنترنت (Offline-First)** عبر قاعدة بيانات SQLite مهيكلة، مع نظام أمان محلي ونسخ احتياطي موثق بتجزئة SHA-256.

### ✨ أبرز المميزات
- **🏢 تعدد المؤسسات مع عزل تام للبيانات (Multi-Tenancy):** إنشاء وإدارة شركات متعددة، تخصيص الشعار والترويسة والرقم الضريبي لكل مؤسسة، والتبديل السريع بينها دون أي تداخل في الدفاتر.
- **📊 شجرة حسابات وقيود مزدوجة صارمة:** دليل حسابات هرمي من 4 مستويات (أصول، خصوم، حقوق ملكية، إيرادات، مصروفات)، أرصدة افتتاحية، وقيود يومية لا تُرحّل إلا بتوازن تام (مدين = دائن).
- **🧾 المبيعات والمشتريات والسندات:** فواتير مبيعات ومشتريات مع الضرائب والخصومات، إدارة العملاء والموردين، وسندات القبض والصرف المرتبطة بالفواتير.
- **📦 إدارة المخزون والمستودعات:** تصنيفات الأصناف، وحدات القياس، مستودعات متعددة، حركات الوارد والصادر والجرد الفعلي، وتقييم المخزون بالمتوسط المرجح.
- **🏦 النقدية والبنوك وأسعار الصرف:** إدارة الصناديق والحسابات البنكية، التحويلات النقدية، المطابقة البنكية، وفروق العملات الأجنبية المحققة.
- **📑 التقارير المالية الختامية ومحرك PDF عربي:** ميزان المراجعة، الأستاذ العام، قائمة الدخل، الميزانية العمومية، كشوفات الحسابات، وتقارير المستودعات مع تصدير PDF احترافي داعم للغة العربية RTL.
- **🔐 الأمان والنسخ الاحتياطي:** تسجيل دخول محلي مشفر بـ SHA-256 مع رمز استرداد (`ALGABRI-XXXX-XXXX`)، قفل التطبيق برمز PIN، سجل التدقيق (Audit Trail)، ونسخ احتياطي واستعادة آمنة لقاعدة البيانات.
- **🎨 واجهة Material 3 متكيفة:** تصميم مالي احترافي بهوية **Algabri**، يدعم الوضع الفاتح والوضع الليلي والنظام التلقائي، مع تخطيط متجاوب للهواتف والأجهزة اللوحية.

---

<a name="-english"></a>
## 🇬🇧 English

### 📖 Executive Overview
**Algabri ERP** is a commercial-grade, offline-first Accounting, Finance, Inventory, and ERP application built with Flutter for small and medium-sized enterprises. It combines strict **double-entry bookkeeping** and **fixed-point financial precision** with a modern Material 3 interface inspired by leading enterprise FinTech platforms.

Designed to operate **100% offline**, Algabri ERP stores all ledgers locally in SQLite with multi-organization data isolation, SHA-256 credential & backup verification, and native Arabic/English RTL/LTR support.

### 🌟 Core Capabilities

| Module | Capabilities | Status |
|---|---|---:|
| **Multi-Organization** | Independent companies, custom logos/headers, strict foreign-key data isolation | **Production Ready** |
| **General Ledger** | 4-level hierarchical Chart of Accounts, opening balances, balanced double-entry journals | **Production Ready** |
| **Invoicing & Parties** | Sales & purchase invoices, tax & discounts, customers, suppliers, aging & statements | **Production Ready** |
| **Cash & Banking** | Cash registers, bank accounts, inter-account transfers, bank reconciliation, multi-currency forex | **Production Ready** |
| **Inventory & WMS** | Items, categories, units of measure, multi-warehouse stock movements, stocktaking, weighted average cost | **Production Ready** |
| **Financial Statements** | Trial Balance, General Ledger, Income Statement, Balance Sheet, Cash Flow, 12 Inventory Reports | **Production Ready** |
| **PDF & Reporting** | Native Arabic RTL PDF engine (`NotoNaskhArabic` / `Tahoma`) + printable HTML reports | **Production Ready** |
| **Security & Backup** | Salted SHA-256 auth, offline recovery codes (`ALGABRI-XXXX-XXXX`), PIN lock, audit log, SHA-256 backups | **Production Ready** |
| **Design System** | Centralized Material 3 tokens (`AppTheme`, `FinancialColors`), Light & Dark modes, responsive tablet/mobile layout | **Production Ready** |

---

<a name="-architecture--هيكلية-المشروع"></a>
## 📂 Architecture / هيكلية المشروع

```text
Algbri ERP/
├── android/                 # Android native configuration, Adaptive Icons & Built-in Kotlin (AGP 9.3.1)
├── assets/                  # Bundled offline Arabic fonts (NotoNaskhArabic, Tahoma) & brand assets
├── lib/
│   ├── core/
│   │   ├── constants/       # Database contract (30 tables, fixed-point scale factors)
│   │   ├── database/        # SQLite helper & schema migrations (V1 -> V4)
│   │   ├── localization/    # Bilingual Arabic/English dictionary (AppStrings)
│   │   ├── services/        # Native platform & share services
│   │   ├── theme/           # Algabri Design System (AppBranding, AppColors, FinancialColors, AppTheme, Typography)
│   │   ├── utils/           # Tabular currency & number formatters
│   │   └── widgets/         # Reusable enterprise components (AppCard, FinancialKpiCard, StatusBadge, AlgabriLogo)
│   ├── features/            # Modular feature-first architecture (12 ERP modules)
│   │   ├── accounts/        # Chart of accounts, cash/bank & transfers
│   │   ├── auth/            # Splash, login, first-time setup & offline recovery
│   │   ├── dashboard/       # Executive KPIs, quick actions, recent entries & adaptive nav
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
│   └── main.dart            # Application bootstrap, theme & locale controller, app-lock lifecycle
├── test/                    # 142 automated unit, database, PDF, and widget tests
└── pubspec.yaml             # Dependencies & asset declarations
```

---

<a name="-getting-started--التثبيت-والتشغيل"></a>
## ⚡ Getting Started / التثبيت والتشغيل

### Prerequisites / المتطلبات
- **Flutter SDK:** `3.50.1+` (Stable channel)
- **Android SDK:** API 36 / Gradle `9.5.0` / AGP `9.3.1`
- **JDK:** Java 17

### Setup & Verification / خطوات التشغيل والفحص

1. **Clone the repository / استنساخ المستودع:**
   ```bash
   git clone https://github.com/AhmedAljbry/Algabri-ERP.git
   cd Algabri-ERP
   ```

2. **Install dependencies / تثبيت الحزم:**
   ```bash
   flutter pub get
   ```

3. **Run static analysis / فحص جودة الكود:**
   ```bash
   flutter analyze
   ```

4. **Run automated test suite / تشغيل الاختبارات (142 اختباراً):**
   ```bash
   flutter test
   ```

5. **Run on device or emulator / تشغيل التطبيق:**
   ```bash
   flutter run
   ```

6. **Build Release APK / بناء حزمة الإنتاج:**
   ```bash
   flutter build apk --release
   ```
   Output: `build/app/outputs/flutter-apk/app-release.apk`

---

## 🔒 Security & Data Integrity / الأمان وسلامة البيانات
- **Fixed-Point Financial Math:** Monetary values are stored as scaled integer minor units (`INTEGER`)—eliminating floating-point rounding drift.
- **Double-Entry Validation:** Unbalanced entries cannot be posted to the General Ledger.
- **Offline Privacy:** Zero mandatory cloud dependencies; user databases (`*.db`, `*.sqlite`), keystores, and credentials are excluded from version control.

---

## 📄 License / الترخيص
This project is proprietary software developed for commercial and enterprise accounting operations. Please contact the repository owner for licensing terms and usage permissions.

---

<div align="center">

**تم التطوير من قبل Eng. Ahmed Algabri**  
**Developed by Eng. Ahmed Algabri**

</div>
