![HARVESTIQ_Poster](assets/images/harvestiq-poster.png)

# HARVESTIQ – Smart Fertiliser Planning & Farm Management

**Grow smarter. Feed your soil. Harvest more.**

HARVESTIQ is a modern Flutter-based agricultural mobile application designed to help farmers plan fertiliser applications, manage farm plots, estimate fertiliser costs and track actual fertiliser usage.

The application combines a practical fertiliser calculation engine, farm management tools, application scheduling, offline-first data storage and Firebase cloud integration to support more organised farm management.

> *Smart. Practical. Data-Driven. Built for Better Farm Management.*

[![Flutter](https://img.shields.io/badge/Flutter-3.8-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.8-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Provider](https://img.shields.io/badge/Provider-6.x-FF6B35?style=flat-square)](https://pub.dev/packages/provider)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=black)](https://firebase.google.com)
[![SharedPreferences](https://img.shields.io/badge/SharedPreferences-2.x-4ECDC4?style=flat-square)](https://pub.dev/packages/shared_preferences)
[![Material 3](https://img.shields.io/badge/Material%203-757575?style=flat-square&logo=material-design&logoColor=white)](https://m3.material.io/)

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

*The demonstration covers the application dashboard, plot management, fertiliser calculations, recommendations, application scheduling, records and account functionality.*

## 📱 Download HARVESTIQ for Android

| 📱 Scan QR Code | 💫 Direct Download |
| :---: | :--- |
| <img src="https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=https://github.com/Emmalise1/HARVESTIQ/releases/latest" width="150" alt="QR Code"> | **[Download HARVESTIQ v1.0.0 APK](https://github.com/Emmalise1/HARVESTIQ/releases/latest)**<br><br>🚀 *Fast & Secure*<br>Requires Android 5.0+ |
| *Scan to download instantly* | *Download from GitHub Releases* |

## 📸 Application Screenshots

### 🌱 Dashboard and Farm Management

| Dashboard                               | Farm Plots |
|-----------------------------------------|---|
| ![Dashboard](screenshots/dashboard.png) | ![Farm Plots](screenshots/farm-plots.png) |
| Farm overview and upcoming activities   | Create and manage farm plots |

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
```
## 🏗️ Architecture Layers Explained
 
HARVESTIQ follows a modular, local-first architecture that separates the user interface, application state, business logic, data models, and backend services.
 
### 🎯 Presentation Layer
 
- **Flutter UI:** Responsive Material Design interfaces for farm management and fertiliser planning.
- **User Interaction:** Forms, navigation, input validation, and interactive controls.
- **Reusable Components:** Shared widgets, typography, colours, and design elements.
- **Provider Integration:** Screens react to application state changes.
 
### 🧠 State Management Layer
 
- **Provider:** Centralised application state management through `AppState`.
- **Reactive Updates:** Automatically refreshes relevant screens when application data changes.
- **Application Coordination:** Manages plots, calculations, schedules, records, and user preferences.
- **State Consistency:** Coordinates local data changes with the application's persistence and synchronisation services.
 
### ⚡ Business Logic Layer
 
- **Calculation Engine:** Calculates fertiliser requirements using plot area, crop nutrient targets, and selected fertiliser products.
- **Unit Conversion:** Supports area conversions between square metres, ares, and hectares.
- **Product Selection:** Evaluates fertiliser products and their nutrient contributions.
- **Schedule Planner:** Helps organise fertiliser application activities.
- **Recommendation Explanations:** Provides understandable explanations of calculation results.
 
### 💾 Data and Persistence Layer
 
- **Local Persistence:** SharedPreferences stores application data locally.
- **Firebase Authentication:** Supports email/password account authentication.
- **Cloud Firestore:** Stores eligible user data in user-specific collections.
- **Offline Support:** Allows supported operations to be saved locally without an active internet connection.
- **Synchronisation Service:** Uploads eligible queued changes to Firestore when connectivity returns.
 
## ✅ Features in Detail
 
| Feature | Details |
|---|---|
| Farm Plot Management | Create, view, update, and manage farm plots with area measurements, crops, and soil information. |
| Fertiliser Calculator | Calculate fertiliser requirements based on plot area, crop nutrient needs, and selected products. |
| Area Conversion | Work with square metres, ares, and hectares. |
| Fertiliser Recommendations | View recommended fertiliser products, quantities, and application guidance. |
| Nutrient Analysis | Evaluate nutrient contributions, potential oversupply, and remaining nutrient deficits. |
| Cost Estimation | Estimate fertiliser costs using available product prices and compare options. |
| Application Scheduling | Organise fertiliser application activities and track upcoming tasks. |
| Reminders | Manage reminders for planned fertiliser applications. |
| Application Records | Record actual fertiliser applications and compare them with recommendations. |
| Application History | Review previous application records and their details. |
| Seasonal Tracking | Maintain seasonal farming and application information. |
| Reports | Generate PDF reports and share relevant application information. |
| Crop and Fertiliser Libraries | Access the application's crop and fertiliser information. |
| Authentication | Register and sign in using Firebase Authentication. |
| Offline Functionality | Save supported information locally when internet connectivity is unavailable. |
| Cloud Synchronisation | Upload eligible locally saved data to user-specific Firestore collections when connectivity returns. |
 
## 🔧 Getting Started
 
### Prerequisites
 
Before running HARVESTIQ, make sure you have:
 
- Flutter SDK compatible with the project's Dart SDK constraint.
- Dart SDK `^3.13.5`.
- Android Studio or Visual Studio Code.
- Flutter and Dart extensions.
- An Android device or emulator.
- A Firebase project if you want to use authentication and cloud synchronisation.
 
### Installation
 
**1. Clone the repository**
 
```bash
git clone https://github.com/Emmalise1/HARVESTIQ.git
cd HARVESTIQ
```

**2. Install dependencies**

```bash
flutter pub get
```

**3. Configure Firebase**

Firebase configuration is required for the backend features. If you only want to run the application locally, you can use its local-only functionality.

For Android Firebase integration, obtain your own `google-services.json` and place it in:

```text
android/app/google-services.json
```

Do not commit Firebase configuration files or private credentials to a public repository.

**4. Run the application**

```bash
flutter run
```

**5. Run tests**

```bash
flutter test
```

### Firebase Configuration

To enable HARVESTIQ's backend functionality:

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/).
2. Register your Android application in the Firebase project.
3. Download the Android configuration file, `google-services.json`.
4. Place the file inside `android/app/`.
5. Enable Email/Password authentication under Firebase Authentication.
6. Create a Cloud Firestore database.
7. Publish the Firestore security rules provided in:

```text
firebase/firestore.rules
```

8. Run the application and test account registration, sign-in, and cloud synchronisation.

**Important:** HARVESTIQ supports local-first operation. Eligible local changes can be uploaded to Firestore when internet connectivity returns. The current implementation does not provide complete cloud-to-device restoration or automatic cross-device data recovery.

## 🧪 Testing

HARVESTIQ includes automated tests for supported application functionality, including backend synchronisation behaviour.

Run the test suite using:

```bash
flutter test
```

To run a specific test file:

```bash
flutter test test/backend_sync_test.dart
```

Recommended manual verification includes:

- Creating and updating farm plots.
- Checking area unit conversions.
- Performing fertiliser calculations.
- Reviewing product recommendations and cost estimates.
- Creating and managing application schedules.
- Recording actual fertiliser applications.
- Generating PDF reports.
- Registering and signing into a Firebase account.
- Saving supported information while offline.
- Reconnecting to the internet and verifying queued data synchronisation.

## 🎨 Theming & Design System

HARVESTIQ uses a consistent visual design system to provide a clear and accessible farming application experience.

The design system includes:

- **Agricultural Identity:** A visual direction inspired by agriculture, soil, crops, and modern farming technology.
- **Colour System:** Coordinated green and neutral tones that reinforce the application's agricultural identity.
- **Typography:** Manrope and Inter font families.
- **Reusable Components:** Shared cards, buttons, input fields, and interface elements.
- **Consistent Layouts:** Structured spacing, readable content, and consistent navigation.
- **Visual Feedback:** Clear interface states for user actions, calculations, and synchronisation.

The central theme and reusable design components are maintained within the `lib/core/` directory.

## 🧠 State Management Summary

HARVESTIQ uses the Provider package for application state management.

- **Provider:** Makes application state available throughout the widget tree.
- **AppState:** Coordinates application data and state changes.
- **Change Notifications:** Keeps relevant screens updated when application information changes.
- **Persistence Integration:** Coordinates state changes with local storage.
- **Backend Integration:** Works with authentication and synchronisation services.
- **Separation of Concerns:** Keeps interface presentation separate from calculation and data-management logic.

This approach helps maintain a modular application structure and makes individual components easier to manage and test.

## 📦 Persistence & Synchronisation Strategy

HARVESTIQ uses a local-first persistence strategy supported by Firebase services.

### Local Storage

SharedPreferences provides local persistence for supported application data, allowing the application to retain information between sessions.

### Firebase Authentication

Firebase Authentication supports account registration and email/password sign-in.

### Cloud Firestore

Firestore stores eligible user data using user-specific collections.

The backend structure separates user data to support access control and data isolation.

### Offline-to-Online Synchronisation

HARVESTIQ supports the following workflow:

1. A user creates or updates supported information.
2. The application saves the change locally.
3. If internet connectivity is unavailable, the eligible change remains queued.
4. When connectivity returns, the synchronisation service attempts to upload the queued information.
5. The application updates its synchronisation status when the upload succeeds.

**Current limitation:** Cloud synchronisation is upload-focused. Full cloud-to-device restoration, automatic migration of all local information, and complete multi-device synchronisation are not currently implemented.

## 🌱 Smart Farming & Calculation System

The fertiliser calculation engine is one of HARVESTIQ's central components.

Its responsibilities include:

- Converting different plot area units into a common calculation unit.
- Evaluating crop nutrient requirements.
- Selecting appropriate fertiliser products.
- Calculating fertiliser quantities.
- Accounting for nutrients already supplied by fertiliser blends.
- Identifying potential nutrient oversupply and remaining deficits.
- Estimating purchase quantities using available package or bag sizes.
- Calculating estimated costs where product prices are available.
- Identifying missing prices and mixed-currency situations.
- Producing explanations to help users understand recommendations.

The calculation engine is implemented separately from the user interface, making the calculation logic easier to maintain and test.

**Agricultural note:** Recommendations and estimated prices are planning aids. Actual fertiliser decisions should be checked against soil test results, local agricultural guidance, and current market prices.

## 🎯 Target Audience

HARVESTIQ is designed for:

- **Farmers:** Individuals who need help planning fertiliser applications.
- **Smallholder Farmers:** Users managing plots of different sizes and crops.
- **Agricultural Learners:** Students and individuals interested in understanding fertiliser planning.
- **Farm Managers:** People organising fertiliser schedules and application records.
- **Agricultural Technology Users:** Individuals interested in using digital tools to support farm management.

## 👥 Contributing

Contributions and suggestions are welcome.

A suggested contribution workflow:

1. Fork the repository.
2. Create a feature branch.

```bash
git checkout -b feat/your-feature-name
```

3. Follow the existing project structure and coding conventions.
4. Add or update tests where appropriate.
5. Update documentation when functionality changes.
6. Commit your changes with a descriptive message.

```bash
git add .
git commit -m "feat: describe your improvement"
git push origin feat/your-feature-name
```

7. Open a Pull Request with a clear explanation of your changes.

Please consider:

- Maintaining the separation between UI, business logic, and data services.
- Adding tests for calculation and synchronisation changes.
- Keeping the documentation up to date.
- Avoiding the inclusion of private Firebase configuration files.
- Preserving the application's local-first functionality.

## 🐛 Known Issues & Limitations

- **Agricultural Data:** Recommendations depend on the accuracy and availability of crop nutrient requirements and fertiliser product information.
- **Price Accuracy:** Estimated costs depend on available product prices and may not reflect current local market prices.
- **Internet Dependency:** Firebase authentication and cloud uploads require an internet connection.
- **Cloud Restoration:** The current backend does not provide complete cloud-to-device restoration or automatic cross-device recovery.
- **Firebase Configuration:** A fresh installation requires its own Firebase Android configuration to enable backend features.
- **Local Storage:** Locally stored information is not automatically guaranteed to be backed up to the cloud.

## 🔮 Future Enhancements

Potential future improvements include:

- Complete cloud-to-device data restoration.
- Improved multi-device synchronisation.
- More crop and fertiliser database entries.
- Integration with verified local fertiliser prices.
- More advanced soil analysis and recommendation support.
- Weather-aware fertiliser application planning.
- Enhanced agricultural reporting and data visualisation.
- Expanded language support.
- More detailed seasonal performance analysis.
- Additional agricultural advisory resources.

## 🙌 Acknowledgements

HARVESTIQ was developed with the support of the following technologies and communities:

- **Flutter and Dart:** For the application development framework and programming language.
- **Provider:** For state management.
- **Firebase:** For authentication and cloud database services.
- **Cloud Firestore:** For cloud data storage.
- **SharedPreferences:** For local persistence.
- **PDF Package:** For report generation.
- **Connectivity Plus:** For connectivity monitoring.
- **Material Design:** For interface design principles.
- **Open-Source Community:** For the tools and packages that support Flutter development.

## 📬 Contact

**Developer:** Emma Lise Iza Kuradusenge  
**Student ID:** 28246  
**Project:** HARVESTIQ

- **GitHub Repository:** [Emmalise1/HARVESTIQ](https://github.com/Emmalise1/HARVESTIQ)
- **Issues and Feedback:** [Report an Issue](https://github.com/Emmalise1/HARVESTIQ/issues)
- **Android Release:** [Download HARVESTIQ v1.0.0](https://github.com/Emmalise1/HARVESTIQ/releases/tag/v1.0.0)

<br>

---

<div align="center">

### 🌟 Ready to Take Control of Your Farm?

**HARVESTIQ – Where agricultural wisdom meets smart technology! 🌱 🚜**

*Empowering farmers to make informed fertiliser decisions through intuitive design, powerful calculation engines, and offline-first reliability.*

<br>

#### 🚀 Start Planning Smarter Today!

[![Plan Fertiliser](https://img.shields.io/badge/🌱_PLAN_FERTILISER-2ea44f?style=for-the-badge&logoColor=white)](#)
[![Manage Plots](https://img.shields.io/badge/🚜_MANAGE_PLOTS-0078D4?style=for-the-badge&logoColor=white)](#)
[![Gain Insights](https://img.shields.io/badge/📊_GAIN_INSIGHTS-2ea44f?style=for-the-badge&logoColor=white)](#)

<br>

*"Your soil, nourished. Your crops, planned. Your harvest, maximised."* 🌾 ✨

<br>

**Happy farming! Let's build better harvests together!** 💪 🌱 🎉

</div>

<br>