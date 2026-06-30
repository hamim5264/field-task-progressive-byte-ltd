# Field Tracker App

A premium, offline-first Field Tracking Flutter application built with Flutter, Clean/BLoC Architecture, Hive local database storage, OpenStreetMap tracking, and background-ready Local Geofencing capabilities.

---

## 🛠️ Project Setup & Installation

### Prerequisites
- **Flutter SDK**: `^3.22.0` (or compatible stable channel)
- **Dart SDK**: `^3.4.0`
- **Android Studio** / **VS Code** with Flutter extension
- **Cocoapods** (if running on iOS)

### Installation Steps

1. **Clone the repository**:
   ```bash
   git clone <repository_url>
   cd field_track
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify compilation & static analysis**:
   ```bash
   flutter analyze
   ```

4. **Run the automated unit test suite**:
   ```bash
   flutter test
   ```

---

## 🚀 How to Run the App

### Running in Development Mode
To launch the app on your connected device or simulator:
```bash
flutter run
```

### Building for Release
- **Android APK**:
  ```bash
  flutter build apk --release
  ```
- **iOS App bundle**:
  ```bash
  flutter build ipa --release
  ```

---

## 📁 Folder Structure Overview

The project is structured following **Clean Architecture** principles separated by feature domains:

```text
lib/
├── core/                       # Core shared utilities, services, and configurations
│   ├── database/               # Hive database setup and LocalStorage interface
│   ├── network/                # Dio client, interceptors, and ApiClient configurations
│   ├── notifications/          # FlutterLocalNotificationsPlugin configuration
│   ├── services/               # Geolocator, Geofencing, and background evaluation engines
│   └── theme/                  # Theme configuration, AppColors, and ThemeModeNotifier
│
├── features/                   # Core business feature modules
│   ├── auth/                   # Authentication module
│   │   ├── data/               # Auth repositories, data sources, and models
│   │   ├── domain/             # Auth use cases and domain entity definition
│   │   └── presentation/       # Auth BLoCs, screens (Login, Profile, Settings), and widgets
│   │
│   ├── locations/              # Location & Geofencing module
│   │   ├── data/               # Location models, API clients, and repositories
│   │   ├── domain/             # Location entities, repositories, and use cases
│   │   └── presentation/       # BLoCs, screens (LocationList, Map, AddEditLocation), and widgets
│   │
│   └── todos/                  # Todos / Tasks Checklist module
│       ├── data/               # Todo models, API data sources, and sync managers
│       ├── domain/             # Todo entities, repositories, and use cases
│       └── presentation/       # BLoCs, screens (TodoList, SyncScreen), and widgets
│
├── get_it_setup.dart           # Dependency Injection configuration using GetIt
└── main.dart                   # Application entry point
```

---

## 🔄 Offline Sync Approach

The application implements an **Offline-First Synchronization** strategy for Todo tasks using local queues:

1. **Local Caching (Hive)**: All fetched tasks are written immediately to a Hive box. If connection drops, the UI loads entirely from this local cache.
2. **Pending Actions Queue**:
   - When offline, checking/unchecking a task marks it locally as completed and sets `isPendingSync = true`.
   - The action is appended to a local sync queue inside Hive.
3. **Smart Conflict Resolution & Synchronization**:
   - The **Sync Center** screen displays all pending actions waiting to be uploaded.
   - When connection is restored, the `TodoSyncManager` pops each pending action and pushes it to the server sequentially via API (`PATCH /api/v1/todos/:id`).
   - If an action succeeds, it is removed from the local pending queue.
4. **Offline Detection Banner**: Uses `ConnectivityPlus` to display an amber alert banner when offline.

---

## 📍 Geofencing & Local Notifications

The application implements an **Interactive Geofence Tracking Engine** allowing field monitoring:

### 1. Engine Architecture
- **GeofenceService**: Handles coordinate evaluation. For each active location, it calculates distance in meters from the user's current GPS position to the center of the geofence using the Haversine formula (`Geolocator.distanceBetween`).
- **Active Status Filtering**: Geofences are only evaluated for locations marked as **Active** by the user. If a location is set to Inactive, geofence breaches are ignored.
- **Entry Alerts & Cooldowns**: When a user crosses the radius boundary (e.g. 200m), the app triggers a local alert. A state machine keeps track of entered geofences to avoid spamming alerts on every position refresh. When the user exits the boundary, the state resets.

### 2. Notifications Logging
- Notification breach events are logged locally to Hive (`notifications_history` box).
- A **Notifications Screen** displays these logs grouped dynamically by date headers (e.g., *Today*, *Yesterday*, *July 02, 2026*).
- Users can clear notification logs via the Cupertino trash action.

### 3. Tap Navigation
- Tapping a notification badge in the OS notification drawer launches the app and uses a global `NavigatorKey` to push the user directly to the `/notifications` screen.

---

## 🗺️ Interactive Maps & Address Autofill

- **Map Widget**: Integrated `flutter_map` (OpenStreetMap) with a circular overlay (`CircleLayer`) indicating the geofence radius.
- **Map Tap Interaction**: Tapping any point on the map automatically updates the latitude/longitude input fields.
- **Address Reverse Geocoding**: On map tap, the app triggers an asynchronous query to the OpenStreetMap **Nominatim API** to fetch the street/location name, autofilling the Location Name field.
- **Use My Current Location**: Uses the `Geolocator` package to query GPS coordinates, check and request permissions dynamically, center the map, and autofill the reverse-geocoded address.

---

## 📦 Key Packages & Dependencies

| Package | Purpose |
| :--- | :--- |
| `flutter_bloc` | Business Logic Component (BLoC) state management pattern |
| `hive` / `hive_flutter` | Lightweight, fast key-value local storage database |
| `dio` | HTTP client with support for custom interceptors |
| `flutter_map` / `latlong2` | OpenStreetMap layout visualizer, markers, and geofence overlays |
| `geolocator` | Retrieve native device GPS coordinates and check permissions |
| `flutter_local_notifications` | Fire local alerts on geofence breaches and handle tray actions |
| `intl` | Date formatting and group header displays |
| `get_it` | Service locator for dependency injection |

---

## ⚠️ Assumptions & Known Limitations

1. **Background evaluation**: True OS background geofencing requires background fetching permission keys, which have been configured in `AndroidManifest.xml` and `Info.plist`. In simulators, boundary evaluation can be fully simulated and verified via unit tests.
2. **Reverse Geocoding Rate Limits**: OpenStreetMap Nominatim API is free but has rate limits. In production, a commercial provider key (e.g. Google Geocoding API) should be substituted.

---

## 👨‍💻 Developer Information

- **Name**: Md. Abdul Hamim
- **Role**: Software Developer | Flutter
- **Email**: [hamim.leon@gmail.com](mailto:hamim.leon@gmail.com)

