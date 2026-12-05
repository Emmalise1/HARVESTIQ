# HARVESTIQ – Smart Fertiliser Planning & Farm Management

**Grow smarter. Feed your soil. Harvest more.**

HARVESTIQ is a modern Flutter-based agricultural mobile application designed to help farmers plan fertiliser applications, manage farm plots, estimate fertiliser costs and track actual fertiliser usage.

The application combines a practical fertiliser calculation engine, farm management tools, application scheduling, offline-first data storage and Firebase cloud integration to support more organised farm management.

> *Smart. Practical. Data-Driven. Built for Better Farm Management.*

![Flutter](https://img.shields.io/badge/Flutter-Mobile-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-Language-0175C2?logo=dart)
![Firebase](https://img.shields.io/badge/Firebase-Backend-FFCA28?logo=firebase)
![Cloud Firestore](https://img.shields.io/badge/Cloud-Firestore-orange?logo=firebase)
![Platform](https://img.shields.io/badge/Platform-Android-green?logo=android)
![Version](https://img.shields.io/badge/Version-1.0.0-success)

---

## 🚀 Project Highlights

- **Smart Fertiliser Calculator:** Calculates fertiliser requirements using plot area, crop information and soil-related inputs.
- **Farm Plot Management:** Create, edit, archive and manage individual farm plots, including area, soil type, planting dates and location information.
- **Nutrient Planning:** Determines nutrient targets and evaluates available fertiliser products to cover those requirements.
- **Fertiliser Recommendations:** Provides product quantities, nutrient coverage and application guidance.
- **Cost Estimation:** Estimates fertiliser purchasing costs and compares alternative product combinations.
- **Application Scheduling:** Creates growth-stage application schedules with reminders, rescheduling and completion tracking.
- **Actual Application Tracking:** Records the fertiliser actually applied and compares it with the original plan.
- **Farm Dashboard:** Displays farm summaries, upcoming applications, recent calculations and seasonal spending information.
- **Crop and Fertiliser Libraries:** Provides editable libraries of crops and fertiliser products.
- **Seasonal Records:** Tracks seasonal yield and spending information.
- **PDF Reports:** Generates printable fertiliser planning reports and supports sharing information.
- **Offline-First Storage:** Saves application data locally so core features remain usable without internet access.
- **Firebase Authentication:** Supports email-and-password authentication through Firebase when configured.
- **Cloud Synchronisation:** Uploads eligible local records to Cloud Firestore, with retry handling when connectivity returns.
- **Customisable Settings:** Supports preferences for measurement units, currency, language and text size.

## 🎬 HARVESTIQ Video Demonstration

Experience HARVESTIQ in action.

[![HARVESTIQ Demo Video](https://img.youtube.com/vi/YOUR_YOUTUBE_VIDEO_ID/maxresdefault.jpg)](https://www.youtube.com/watch?v=YOUR_YOUTUBE_VIDEO_ID)

The demonstration covers the application dashboard, plot management, fertiliser calculations, recommendations, application scheduling, records and account functionality.

## 📱 Download HARVESTIQ for Android

| 📱 Scan QR Code | 💫 Direct Download |
| :---: | :--- |
| <img src="https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=https://github.com/Emmalise1/HARVESTIQ/releases/latest" width="150" alt="QR Code"> | **[Download HARVESTIQ v1.0.0 APK](https://github.com/Emmalise1/HARVESTIQ/releases/latest)**<br><br>🚀 *Fast & Secure*<br>Requires Android 5.0+ |
| *Scan to download instantly* | *Download from GitHub Releases* |

## 📸 Application Screenshots

### 🌱 Dashboard and Farm Management

| Dashboard | Farm Plots |
|---|---|
| ![Dashboard](screenshots/dashboard.png) | ![Farm Plots](screenshots/farm-plots.png) |
| Farm overview and upcoming activities | Create and manage farm plots |

### 🧮 Fertiliser Calculation

| Calculator | Recommendations |
|---|---|
| ![Calculator](screenshots/calculator.png) | ![Recommendations](screenshots/recommendations.png) |
| Enter plot and crop information | Review nutrient targets and fertiliser quantities |

### 📅 Application Planning

| Application Schedule | Application Records |
|---|---|
| ![Schedule](screenshots/schedule.png) | ![Records](screenshots/application-records.png) |
| Plan fertiliser application stages | Record actual fertiliser usage |

### 📊 Reports and Settings

| Seasonal Reports | Settings |
|---|---|
| ![Reports](screenshots/reports.png) | ![Settings](screenshots/settings.png) |
| Review seasonal information | Manage application preferences |

## 🧩 Architecture Overview

HARVESTIQ follows a layered Flutter application structure that separates user interface components, application state, calculation logic, data models and backend services.

| Layer | Responsibility | Implementation |
|---|---|---|
| Core | Theme, localisation, formatting and reusable widgets | `lib/core/` |
| Data | Application state and local persistence | `lib/data/` |
| Engine | Fertiliser calculations, unit conversion and scheduling | `lib/engine/` |
| Models | Farm plots, crops, fertilisers and application records | `lib/models/` |
| Screens | Application screens and user interactions | `lib/screens/` |
| Services | PDF generation and backend integration | `lib/services/` |
| Backend | Authentication, Firestore storage and synchronisation | `lib/services/backend/` |

### Application Data Flow

```mermaid
graph TD
    %% Define styles
    classDef user fill:#f9f9f9,stroke:#333,stroke-width:2px,color:#000;
    classDef ui fill:#FF6B35,stroke:#333,stroke-width:2px,color:#fff;
    classDef state fill:#1A535C,stroke:#333,stroke-width:2px,color:#fff;
    classDef engine fill:#4ECDC4,stroke:#333,stroke-width:2px,color:#000;
    classDef local fill:#757575,stroke:#333,stroke-width:2px,color:#fff;
    classDef cloud fill:#FFCA28,stroke:#333,stroke-width:2px,color:#000;

    User([Farmer / User]):::user -->|Enters plot & crop data| UI[Flutter UI Layer]:::ui
    
    UI -->|Watches state| Provider[Provider State Management]:::state
    Provider -->|Notifies UI| UI
    
    Provider -->|Sends inputs| Engine[Fertiliser Calculation Engine]:::engine
    Engine -->|Returns quantities & schedules| Provider
    
    Provider -->|Saves locally first| Local[(SharedPreferences\nLocal Storage)]:::local
    
    Local -->|Queues eligible records| Sync[Cloud Sync Service]:::state
    
    Sync -->|Attempts upload| Network{Internet\nAvailable?}
    
    Network -->|Yes| Cloud[(Cloud Firestore)]:::cloud
    Network -->|No / Fails| Queue[Retry Queue]:::local
    
    Queue -.->|Retries on reconnect| Sync

```
### State Management – Provider

HARVESTIQ uses Provider to expose and manage application state.

Provider helps separate interface components from application data and business logic, allowing screens to respond to state changes without duplicating application logic.

### Fertiliser Calculation Approach

The calculation engine follows a structured nutrient-planning process:

1. Convert the selected plot area into hectares.
2. Calculate nutrient requirements using the plot area and selected nutrient targets.
3. Evaluate available fertiliser products against the nutrient requirements.
4. Prioritise nutrient coverage while considering product prices when available.
5. Avoid counting nutrients supplied by fertiliser blends more than once.
6. Calculate required product quantities and round purchasing quantities up to whole bags where applicable.
7. Generate a growth-stage application schedule and explain the resulting calculation.

The application reports nutrient deficits, possible oversupply, unavailable prices and mixed-currency limitations rather than silently hiding them.

> **Important:** Fertiliser recommendations and demonstration prices are planning estimates. Farmers should confirm recommendations using soil tests and guidance from qualified local agricultural extension professionals.

## 🛠 Technology Stack

| Category | Technology |
|---|---|
| Framework | Flutter |
| Programming Language | Dart |
| State Management | Provider |
| Local Storage | SharedPreferences |
| Authentication | Firebase Authentication |
| Cloud Database | Cloud Firestore |
| Connectivity | connectivity_plus |
| Data Formatting | intl |
| Unique Identifiers | uuid |
| PDF Generation | pdf |
| Sharing | share_plus |
| Security Utilities | crypto |
| Testing | Flutter Test |
| Code Quality | Flutter Lints |
| Typography | Manrope and Inter |

## 📂 Project Folder Structure

```text
HARVESTIQ/
│
├── android/
├── assets/
│   ├── fonts/
│   └── images/
│
├── docs/
│   └── backend/
│       ├── architecture.md
│       ├── data-migration.md
│       ├── firebase-setup.md
│       ├── firestore-schema.md
│       ├── offline-sync.md
│       ├── security-rules.md
│       └── testing.md
│
├── firebase/
│   ├── firebase.json
│   └── firestore.rules
│
├── lib/
│   ├── core/
│   │   ├── l10n/
│   │   ├── theme/
│   │   └── widgets/
│   │
│   ├── data/
│   │   ├── app_state.dart
│   │   └── farm_snapshot.dart
│   │
│   ├── engine/
│   │
│   ├── models/
│   │
│   ├── screens/
│   │
│   ├── services/
│   │   └── backend/
│   │       ├── cloud_auth.dart
│   │       ├── cloud_documents.dart
│   │       ├── cloud_store.dart
│   │       ├── cloud_sync_service.dart
│   │       ├── firebase_cloud_auth.dart
│   │       ├── firestore_cloud_store.dart
│   │       ├── harvest_backend.dart
│   │       └── sync_types.dart
│   │
│   └── main.dart
│
├── test/
│   └── backend_sync_test.dart
│
├── pubspec.yaml
├── pubspec.lock
└── README.md