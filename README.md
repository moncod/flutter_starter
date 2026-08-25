# Flutter Starter

A small, reusable Flutter foundation for applications backed by a Laravel REST API. It uses Material 3, feature-first organization, and only the core packages needed to grow cleanly.

## Architecture

`lib/core` holds application-wide infrastructure and never depends on features. `lib/features` groups business code by feature; a feature can contain `data`, `domain`, and `presentation` layers when it needs them. `lib/shared` is for reusable UI, extensions, and neutral models.

```
lib/
  core/          # configuration, networking, router, storage, theme, errors
  features/
    auth/        # Laravel Sanctum-ready boundaries and presentation state
    dashboard/   # placeholder presentation screen
    home/        # starter landing screen
  shared/        # reusable, feature-neutral code
```

The root route is a splash screen that restores the local session before directing to `/login` or `/dashboard`. Routes for `/forgot-password`, `/reset-password`, `/profile`, `/settings`, and `/notifications` are also included. `AppRouter` accepts an `AuthController`, so an authentication redirect can be added without restructuring routes.

## Password reset deep links

Android and iOS register the `flutterstarter` custom scheme. Flutter's built-in
deep-link handling forwards both initial and subsequent links to `go_router`, so
no additional link package is required.

```text
Forgot Password -> Laravel email -> Flutter deep link -> Reset Password
-> Laravel reset API -> Login
```

Configure Laravel with `PASSWORD_RESET_URL=flutterstarter://app/reset-password`.
A local test URL looks like:

```text
flutterstarter://app/reset-password?token=TOKEN&email=user%2Btest%40example.com
```

Open it on Android with `adb shell am start -a android.intent.action.VIEW -d
'<url>'` or on iOS Simulator with `xcrun simctl openurl booted '<url>'`.
Production deployments should migrate to verified Android App Links and iOS
Universal Links, then set `PASSWORD_RESET_URL` to the corresponding HTTPS URL.

## UI foundation

Material 3 themes centralize the seed color, component shapes, and spacing. Reusable UI primitives are in `lib/shared/widgets`, including buttons, fields, password visibility, logo, cards, scaffold, and loading/empty/error/offline states. Screens use responsive constraints and a dashboard grid that adapts from two columns on phones to five columns on wide displays.

## Main packages

- `provider` for lightweight dependency exposure
- `mobx` and `flutter_mobx` for observable presentation state
- `go_router` for declarative navigation
- `dio` for Laravel API requests, authorization, interceptors, and mapped errors
- `freezed` / `json_serializable` for future immutable DTOs and JSON models
- `flutter_secure_storage` for tokens and sensitive values
- `shared_preferences` for non-sensitive preferences

## Run

```bash
flutter pub get
flutter run --dart-define=ENV=development --dart-define=API_BASE_URL=https://api.example.test
```

Run checks with `dart analyze` and `flutter test`.

## Environments

Use Dart defines rather than committing secrets. Supported `ENV` values are `development`, `staging`, and `production`. `API_BASE_URL` is the Laravel server origin (for example, `http://10.0.2.2:8000`); the client appends `/api/v1`. It is intentionally empty by default, so production endpoints are never hardcoded.

Copy the committed sample before running locally, then replace its URL with the appropriate Laravel API URL. The `10.0.2.2` address is the Android emulator's host-machine alias; use your computer's LAN IP for a physical device.

```bash
cp env.example.json env.development.json
flutter run --dart-define-from-file=env.development.json
```

`env.*.json` files are ignored by Git, while `env.example.json` remains the safe shared template. Do not put tokens, passwords, or other secrets in these files.

```bash
flutter run --dart-define=ENV=staging --dart-define=API_BASE_URL=https://staging-api.example.com
```

For CI, supply the same defines from secure CI variables.

## Add a feature

Create `lib/features/<feature_name>/`. Start with `presentation/screens`, `presentation/widgets`, and `presentation/controllers`. Add `domain/entities`, `domain/repositories`, and `domain/usecases` only when the feature needs business boundaries. Put API DTOs, data sources, and repository implementations in `data`.

## Laravel integration

`ApiClient` calls the Laravel `/api/v1` endpoints, sets JSON headers, adds a stored Sanctum Bearer token, applies timeouts, clears a token after a `401`, and converts API failures (including `422` field errors) into `AppError`. `AuthRepository` stores a successful login token through `SecureStorage`; its remote data source owns `/auth/login`, `/auth/me`, and `/auth/logout`. Feature data sources should use the shared `ApiClient`, never call Dio directly from UI code.

## Notifications and Firebase Cloud Messaging

The Notification Center loads paginated history and unread counts from Laravel. Its MobX controller owns loading, empty, error, pagination, and read/unread state. The dashboard badge is refreshed after authentication, app resume, foreground push receipt, and read operations; no polling is used.

`NotificationService` centralizes Firebase initialization, one-time permission prompting, token refresh, foreground local display, background registration, terminated-state initial messages, and tap events. `DeviceTokenManager` registers the current token after login/session restoration and removes it before logout; cleanup failure does not prevent logout. A refreshed token is registered only while authenticated.

Push routes are allowlisted. The current safe destination is `/notifications`; missing or unknown routes fall back there. If a push is tapped while logged out, the destination remains pending until login. Push payloads should contain only safe hints such as `notification_id`, `type`, and `route`; authoritative content comes from Laravel.

Required packages are `firebase_core`, `firebase_messaging`, and `flutter_local_notifications`. The app catches missing Firebase configuration so Laravel-backed in-app notifications remain usable.

### Android setup

1. Register Android application ID `com.monrock.flutter_starter` (or update the starter ID first) in Firebase.
2. Place the generated `google-services.json` at `android/app/google-services.json`. The Google Services Gradle plugin is applied only when this file exists, so unconfigured local builds remain possible.
3. Android 13+ notification permission and the stable high-importance `general` channel are configured in the manifest/service.
4. Replace the launcher icon with a suitable monochrome notification icon for production if required by the design.

### iOS setup

1. Register the Runner bundle ID in Firebase and place `GoogleService-Info.plist` in `ios/Runner`, adding it to the Runner target in Xcode.
2. Enable Push Notifications and Background Modes → Remote notifications for Runner. The entitlements and background mode keys are prepared without removing the existing reset-password deep-link configuration.
3. Create an APNs authentication key in Apple Developer and upload it under Firebase Console → Project Settings → Cloud Messaging.
4. Use the correct `aps-environment` entitlement/provisioning profile for production signing.

Real delivery requires a configured Firebase/APNs project and physical device (or supported Android emulator). Test the full path by logging in, confirming `POST /device-tokens`, creating a Laravel database notification, running the Laravel queue worker, receiving/tapping the push, and confirming the Notification Center/read badge state. Automated tests do not contact Firebase.


==================================================================================
បាន។ ខាងក្រោមនេះគឺជាការពន្យល់ **Flutter Starter Architecture** នេះជាភាសាខ្មែរ ដោយផ្តោតលើថា **វាជាអ្វី, ហេតុអ្វីរៀបចំបែបនេះ និងពេលអភិវឌ្ឍ App ពិតប្រាកដ ត្រូវប្រើវាយ៉ាងដូចម្តេច**។

---

# 🏗️ 1. Flutter Starter គឺជាអ្វី?

**Flutter Starter** គឺជា Project គំរូដំបូង ដែលរៀបចំ Architecture និង Infrastructure សំខាន់ៗរួចជាស្រេច ដើម្បីឱ្យយើងអាចយកទៅចាប់ផ្តើមបង្កើត Application ថ្មីបានលឿន។

ក្នុងករណីនេះ វាត្រូវបានរចនាឡើងសម្រាប់៖

> **Flutter Mobile App → Laravel REST API → Database**

ឧទាហរណ៍៖

```text
Flutter App
    │
    │ HTTPS / JSON
    ▼
Laravel REST API
    │
    ▼
PostgreSQL / MySQL
```

វាមិនមែនជា App ពេញលេញទេ។ វាជា **Foundation / Boilerplate / Starter Architecture** ដែលរៀបចំផ្លូវសម្រាប់យើង។

---

# 🧱 2. Architecture សំខាន់

Project មាន 3 ផ្នែកធំៗ៖

```text
lib/
│
├── core/
│
├── features/
│
└── shared/
```

គំនិតសំខាន់គឺ៖

> **Core = Infrastructure**
> **Features = Business Features**
> **Shared = Reusable Components**

---

# 3. `lib/core/` — Infrastructure របស់ App

`core` គឺជាផ្នែកដែល App ទាំងមូលប្រើប្រាស់។

ឧទាហរណ៍៖

```text
lib/core/

├── config/
├── networking/
├── router/
├── storage/
├── theme/
└── errors/
```

### `config/`

រក្សាទុក Configuration ដូចជា៖

```text
Environment
API Base URL
App configuration
```

ឧទាហរណ៍៖

```text
development
staging
production
```

---

### `networking/`

ទទួលខុសត្រូវចំពោះ API។

ឧទាហរណ៍៖

```text
ApiClient
Dio
Interceptors
Authorization
Error mapping
Timeout
```

UI មិនគួរធ្វើ៖

```dart
Dio().get(...)
```

ដោយផ្ទាល់ទេ។

គួរធ្វើតាម៖

```text
Screen
  ↓
Controller
  ↓
Repository
  ↓
Data Source
  ↓
ApiClient
  ↓
Laravel
```

នេះធ្វើឱ្យ Architecture មានរបៀបរៀបរយ។

---

# 4. `storage/`

ប្រើសម្រាប់រក្សាទុក Data នៅលើ Device។

មាន 2 ប្រភេទសំខាន់៖

### Sensitive Data

ឧទាហរណ៍៖

```text
Access Token
Refresh Token
Secret
```

ប្រើ៖

```text
flutter_secure_storage
```

### Non-sensitive Data

ឧទាហរណ៍៖

```text
Theme mode
Language
First launch
Preferences
```

ប្រើ៖

```text
shared_preferences
```

ដូច្នេះ៖

```text
Token
 ↓
Secure Storage
```

ប៉ុន្តែ៖

```text
Dark Mode
 ↓
Shared Preferences
```

---

# 5. `router/`

ប្រើសម្រាប់គ្រប់គ្រង Navigation របស់ App។

Starter នេះប្រើ៖

**go_router**

ឧទាហរណ៍ Route៖

```text
/
├── /login
├── /forgot-password
├── /dashboard
├── /profile
├── /settings
└── /notifications
```

---

# 🚀 6. Root Route = Splash

ពេល User បើក App មិនគួរបង្ហាញ Login ភ្លាមៗទេ។

Flow គឺ៖

```text
App Start
    ↓
Splash
    ↓
Restore Session
    ↓
Token មាន?
   /   \
 Yes    No
  ↓      ↓
Dashboard Login
```

ឧទាហរណ៍៖

```text
User បិទ App
      ↓
បើក App វិញ
      ↓
Splash
      ↓
ពិនិត្យ Token
      ↓
Token valid
      ↓
Dashboard
```

នេះមានន័យថា User មិនចាំបាច់ Login រាល់ពេលបើក App។

---

# 🔐 7. Authentication ជាមួយ Laravel Sanctum

Architecture នេះត្រៀម Boundary សម្រាប់៖

**Laravel Sanctum**

Flow អាចជា៖

```text
Flutter
   │
   │ POST /login
   ▼
Laravel
   │
   │ Token
   ▼
Flutter
   │
   ▼
SecureStorage
```

បន្ទាប់មក API Request:

```http
Authorization: Bearer TOKEN
```

`ApiClient` នឹងអាចយក Token ពី Storage ហើយបន្ថែមទៅ Request ដោយស្វ័យប្រវត្តិ។

---

# 📦 8. `features/` — បេះដូងនៃ Application

នេះជាគំនិតសំខាន់បំផុតមួយ។

ជំនួសឱ្យរៀបចំតាមប្រភេទ File៖

```text
screens/
controllers/
models/
services/
```

យើងរៀបចំតាម **Business Feature**។

```text
features/

├── auth/
├── dashboard/
└── home/
```

ពេល App ធំឡើង អាចមាន៖

```text
features/

├── auth/
├── dashboard/
├── users/
├── reports/
├── projects/
├── notifications/
├── settings/
└── profile/
```

នេះហៅថា៖

> **Feature-First Architecture**

---

# 🧩 9. Feature មួយអាចមាន 3 Layers

ឧទាហរណ៍ `reports`៖

```text
features/
└── reports/

    ├── data/
    ├── domain/
    └── presentation/
```

---

## Presentation

អ្វីដែល User មើលឃើញ៖

```text
screens/
widgets/
controllers/
```

ឧទាហរណ៍៖

```text
ReportListScreen
ReportDetailScreen
ReportController
ReportCard
```

---

## Domain

Business Logic សំខាន់ៗ៖

```text
entities/
repositories/
usecases/
```

ឧទាហរណ៍៖

```text
Report
ReportRepository
GetReports
SubmitReport
ApproveReport
```

Domain មិនគួរដឹងថា Data មកពី Laravel, SQLite ឬ API ទេ។

---

## Data

ទាក់ទងនឹងប្រភព Data៖

```text
models/
datasources/
repositories/
```

ឧទាហរណ៍៖

```text
ReportDto
ReportRemoteDataSource
ReportRepositoryImpl
```

Flow៖

```text
UI
 ↓
Controller
 ↓
UseCase
 ↓
Repository
 ↓
DataSource
 ↓
ApiClient
 ↓
Laravel
```

---

# 🧠 10. ហេតុអ្វីមិនដាក់ Business Logic នៅ UI?

ឧទាហរណ៍ **មិនល្អ**៖

```dart
onPressed: () async {
  final response = await Dio().post(...);

  if (...) {
    ...
  }
}
```

Screen កំពុងធ្វើការងារច្រើនពេក៖

```text
UI
+
API
+
Business Logic
+
Error Handling
```

ពេល App ធំឡើង វានឹងពិបាក Maintain។

Architecture ថ្មី៖

```text
Button
 ↓
Controller
 ↓
UseCase
 ↓
Repository
 ↓
API
```

ដូច្នេះ UI ផ្តោតលើ **Presentation**។

---

# ♻️ 11. `lib/shared/`

`shared` គឺសម្រាប់អ្វីដែលអាចប្រើឡើងវិញ ហើយ **មិនជាប់នឹង Feature ណាមួយ**។

ឧទាហរណ៍៖

```text
shared/

├── widgets/
├── extensions/
└── models/
```

### Widgets

មានដូចជា៖

```text
AppButton
AppTextField
PasswordField
AppLogo
AppCard
AppScaffold
LoadingState
EmptyState
ErrorState
OfflineState
```

ឧទាហរណ៍៖

```dart
AppButton(
  label: 'Login',
  onPressed: login,
)
```

ជំនួសឱ្យបង្កើត Button Design ថ្មីរាល់ Screen។

---

# 🎨 12. Material 3

Starter នេះប្រើ **Material 3**។

Theme ត្រូវបាន Centralize៖

```text
core/theme/
```

ដូច្នេះ Color, Typography, Shape, Spacing អាចគ្រប់គ្រងពីកន្លែងកណ្តាល។

ឧទាហរណ៍ Concept៖

```text
AppTheme
 ├── ColorScheme
 ├── Typography
 ├── ButtonTheme
 ├── CardTheme
 └── InputTheme
```

អត្ថប្រយោជន៍គឺ៖

> ប្តូរ Design ទាំង App ពីកន្លែងមួយបាន។

---

# 📱 13. Responsive UI

Dashboard Grid ត្រូវបានរៀបចំឱ្យ Responsive។

ឧទាហរណ៍៖

```text
Phone
┌───────┬───────┐
│ Card  │ Card  │
├───────┼───────┤
│ Card  │ Card  │
└───────┴───────┘
       2 columns
```

Tablet / Desktop អាចពង្រីក៖

```text
┌────┬────┬────┬────┬────┐
│ 1  │ 2  │ 3  │ 4  │ 5  │
└────┴────┴────┴────┴────┘

       5 columns
```

នេះមានន័យថា UI មិនចងជាប់នឹង Screen Size មួយទេ។

---

# 📦 14. Main Packages

## Provider

ប្រើសម្រាប់ Dependency Exposure / Dependency Injection សាមញ្ញ។

```text
Provider
   ↓
Controller / Service
```

---

## MobX

ប្រើសម្រាប់ Observable State។

ឧទាហរណ៍៖

```text
loading = true
      ↓
UI automatically rebuild
      ↓
loading = false
```

មាន៖

```text
mobx
flutter_mobx
```

---

## go_router

Navigation និង Route Management។

```text
/login
/dashboard
/profile
/settings
```

---

## Dio

HTTP Client សម្រាប់ Laravel API។

អាចគ្រប់គ្រង៖

```text
GET
POST
PUT
DELETE
Headers
Token
Timeout
Interceptor
Errors
```

---

## Freezed + JSON Serializable

ត្រៀមសម្រាប់ Data Models។

ឧទាហរណ៍ Concept៖

```text
Laravel JSON
      ↓
DTO
      ↓
Domain Entity
```

Freezed ជួយធ្វើ Immutable Model និង code generation។

---

## flutter_secure_storage

សម្រាប់ Data ដែល Sensitive។

ជាពិសេស៖

```text
Authentication Token
```

---

## shared_preferences

សម្រាប់ Preference ធម្មតា៖

```text
language
theme
onboarding_completed
```

---

# 🌍 15. Environment Management

មិនគួរសរសេរ៖

```dart
const apiUrl = "https://production-api.com";
```

នៅក្នុង Source Code ទេ។

ប្រើ៖

```text
Dart Define
```

ឧទាហរណ៍៖

### Development

```bash
flutter run \
--dart-define=ENV=development \
--dart-define=API_BASE_URL=https://api.example.test
```

### Staging

```bash
flutter run \
--dart-define=ENV=staging \
--dart-define=API_BASE_URL=https://staging-api.example.com
```

### Production

```text
ENV=production
API_BASE_URL=https://api.example.com
```

គំនិតគឺ៖

```text
Same Codebase
      │
      ├── Development
      ├── Staging
      └── Production
```

ប៉ុន្តែ Configuration ខុសគ្នា។

---

# 🔄 16. API Request Flow

នេះជាផ្នែកដែលសំខាន់សម្រាប់ Flutter + Laravel របស់អ្នក។

ឧទាហរណ៍ User ចង់យក Reports។

```text
ReportScreen
      ↓
ReportController
      ↓
GetReportsUseCase
      ↓
ReportRepository
      ↓
ReportRemoteDataSource
      ↓
ApiClient
      ↓
Dio
      ↓
Laravel API
      ↓
PostgreSQL
```

Response ត្រឡប់មក៖

```text
PostgreSQL
    ↓
Laravel
    ↓
JSON
    ↓
Dio
    ↓
DTO
    ↓
Entity
    ↓
Controller
    ↓
Screen
```

នេះជាការបែងចែក Responsibility យ៉ាងច្បាស់។

---

# ❌ 17. អ្វីដែល Starter នេះហាមមិនឱ្យធ្វើ

ឧទាហរណ៍ មិនគួរ៖

```text
Screen
  ↓
Dio
  ↓
Laravel
```

នោះទេ។

ក៏មិនគួរ៖

```text
Feature A
   ↓
Feature B
   ↓
Feature C
```

ដោយគ្មាន Boundary ច្បាស់លាស់។

ជំនួសវិញ៖

```text
Feature
   ↓
Domain Boundary
   ↓
Repository
```

---

# 🆕 18. ពេលបង្កើត Feature ថ្មី

ឧទាហរណ៍យើងចង់បង្កើត `projects`។

ចាប់ផ្តើមពី៖

```text
lib/features/projects/
```

ដំបូង៖

```text
projects/
└── presentation/
    ├── screens/
    ├── widgets/
    └── controllers/
```

បើ Feature ចាប់ផ្តើមមាន Business Logic ច្រើន៖

```text
projects/

├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
│
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
│
└── presentation/
    ├── screens/
    ├── widgets/
    └── controllers/
```

**មិនចាំបាច់បង្កើត 3 Layers គ្រប់ Feature តាំងពីដំបូងទេ។**

នេះជាចំណុចល្អរបស់ Architecture នេះ៖

> **Start simple → add complexity only when needed.**

---

# 🧭 19. ទំនាក់ទំនងរវាង `core`, `features`, `shared`

អាចគិតជារូបភាពបែបនេះ៖

```text
                    Flutter App
                        │
        ┌───────────────┼───────────────┐
        ▼               ▼               ▼
      CORE          FEATURES          SHARED
        │               │               │
        │        ┌──────┼──────┐        │
        │        ▼      ▼      ▼        │
        │      Auth   Reports  Users     │
        │        │      │      │        │
        └────────┴──────┴──────┴────────┘
```

គោលការណ៍៖

### Core

> App-wide infrastructure

### Features

> Business functionality

### Shared

> Reusable neutral components

---

# 🏆 20. ចំណុចសំខាន់បំផុត

Architecture នេះអាចសង្ខេបជា៖

```text
┌─────────────────────────────┐
│       PRESENTATION          │
│ Screens / Widgets / State   │
└──────────────┬──────────────┘
               ↓
┌─────────────────────────────┐
│           DOMAIN            │
│ Entities / UseCases / Repo  │
└──────────────┬──────────────┘
               ↓
┌─────────────────────────────┐
│            DATA             │
│ DTO / DataSource / API      │
└──────────────┬──────────────┘
               ↓
┌─────────────────────────────┐
│            CORE             │
│ Dio / Storage / Router      │
└──────────────┬──────────────┘
               ↓
          Laravel API
```

ប៉ុន្តែ **មិនមែនគ្រប់ Feature ត្រូវមាន Layer ទាំងអស់នោះទេ**។

---

## 🎯 សម្រាប់ Project Flutter + Laravel របស់អ្នក

Architecture នេះសមស្របខ្លាំង ប្រសិនបើអ្នកមានគម្រោងបង្កើត App ជាច្រើនដែលប្រើ Pattern ដូចគ្នា៖

```text
Flutter Starter
      │
      ├── Authentication
      ├── API Client
      ├── Secure Storage
      ├── Routing
      ├── Theme
      ├── Error Handling
      └── Responsive UI
             │
             ▼
     ┌─────────────────┐
     │   Your Features │
     ├─────────────────┤
     │ Dashboard       │
     │ Reports         │
     │ Projects        │
     │ Users           │
     │ Notifications   │
     │ Settings        │
     └─────────────────┘
             │
             ▼
       Laravel REST API
             │
             ▼
          Database
```

**គំនិតសំខាន់បំផុតគឺ៖** កុំចាប់ផ្តើម Project ថ្មីដោយសរសេរ `Screen → Dio → Laravel` រាល់ពេល។ បង្កើត **Starter Foundation** មួយដែលមាន `Core + Feature-first + Shared UI + API + Auth + Routing + Environment` រួចហើយ បន្ទាប់មក Feature ថ្មីៗគ្រាន់តែបន្ថែមចូលទៅក្នុង `features/`។ វានឹងធ្វើឱ្យ Project របស់អ្នកងាយ **scale, maintain, test និង reuse** ជាងមុន។
