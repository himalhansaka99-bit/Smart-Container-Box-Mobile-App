<div align="center">

<img src="assets/icons/app_icon.png" alt="Smart Container Box Logo" width="120" height="120" style="border-radius: 28px;"/>

# 📦 Smart Container Box

### IoT-Powered Smart Container Monitoring System

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Realtime_DB-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Android](https://img.shields.io/badge/Android-SDK_21+-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://developer.android.com)
[![License](https://img.shields.io/badge/License-MIT-purple?style=for-the-badge)](LICENSE)

*Real-time sensor monitoring for smart logistics & container tracking*

</div>

---

## 📱 Overview

**Smart Container Box** is a Flutter mobile application that connects to an IoT-enabled smart container via **Firebase Realtime Database**. It provides live monitoring of environmental conditions, air quality, weight, and GPS location — all from your smartphone.

> Designed for logistics, supply chain management, and smart warehousing solutions where real-time container condition monitoring is critical.

---

## ✨ Features

| Feature | Description |
|---|---|
| 🌡️ **Temperature Monitoring** | Dual sensor readings — BMP & DHT sensor data in real-time |
| 💧 **Humidity & Pressure** | Environmental condition tracking with live updates |
| ⚗️ **Air Quality (MQ Sensor)** | Gas/smoke detection in parts-per-million (ppm) |
| ⚖️ **Weight Measurement** | Load cell-based weight tracking with precision (±0.0001 kg) |
| 📍 **GPS Tracking** | Live container location with latitude, longitude & altitude |
| 🗺️ **Interactive Map** | Flutter Map integration for visual GPS tracking |
| 📷 **Camera Feed** | Built-in camera screen for container inspection |
| 🔥 **Firebase Integration** | Auto-refresh every 3 seconds via Firebase REST API |
| 🌙 **Dark / Light Mode** | Fully themed UI with persistent theme preference |
| 🔐 **Authentication** | Secure login & registration with session management |

---

## 🏗️ Architecture

```
smart_container_app/
├── lib/
│   ├── main.dart                    # App entry point, theme setup & navigation
│   ├── firebase_options.dart        # Firebase project configuration
│   ├── screens/
│   │   ├── dashboard_screen.dart    # Real-time sensor dashboard
│   │   ├── gps_screen.dart          # Interactive GPS map
│   │   ├── camera_screen.dart       # Camera / CCTV feed
│   │   ├── profile_screen.dart      # User profile management
│   │   ├── login_screen.dart        # Authentication
│   │   └── register_screen.dart     # User registration
│   ├── services/
│   │   ├── auth_service.dart        # Login / session management
│   │   └── theme_service.dart       # Theme persistence (SharedPreferences)
│   └── widgets/
│       └── sensor_card.dart         # Reusable sensor data card widget
├── android/                         # Android native configuration
├── assets/
│   └── icons/app_icon.png           # App icon
└── pubspec.yaml
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter 3.x (Dart 3.13+) |
| **Backend / Database** | Firebase Realtime Database (REST API) |
| **Maps** | flutter_map + latlong2 |
| **Location** | geolocator + permission_handler |
| **HTTP Client** | http package |
| **Camera** | webview_flutter |
| **Storage** | shared_preferences |
| **UI** | Material 3 Design System |

---

## 🔌 IoT Hardware Integration

The app reads from an embedded IoT device (ESP32/Arduino) that pushes sensor data to Firebase Realtime Database in the following JSON format:

```json
{
  "SmartContainer": {
    "BMP_Temperature": 28.45,
    "DHT_Temperature": 27.80,
    "Humidity": 65.2,
    "Pressure": 1013.5,
    "GasValue": 120,
    "Weight": 2.3456,
    "GPS": {
      "Latitude": 6.9271,
      "Longitude": 79.8612,
      "Altitude": 10.5
    }
  }
}
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.13.0
- Android Studio / VS Code
- Android device or emulator (API 21+)
- Firebase project with Realtime Database enabled

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/himalhansaka99-bit/Smart-Container-Box-Mobile-App.git
   cd Smart-Container-Box-Mobile-App
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
   - Enable **Realtime Database**
   - Download `google-services.json` and place it in `android/app/`
   - Update `lib/firebase_options.dart` with your project credentials

4. **Update the database URL**
   
   In `lib/screens/dashboard_screen.dart`, update:
   ```dart
   static const String _dbUrl =
     'https://YOUR-PROJECT-ID-default-rtdb.firebaseio.com/SmartContainer.json';
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

---

## 📸 Screenshots

> *(Add screenshots here once the app is running on device)*

| Dashboard | GPS Map | Profile |
|---|---|---|
| *Live sensor data* | *Container location* | *User settings* |

---

## 📦 Dependencies

```yaml
dependencies:
  flutter_map: ^8.1.1        # Interactive map rendering
  geolocator: ^13.0.2        # Device GPS access
  http: ^1.6.0               # Firebase REST API calls
  latlong2: ^0.9.1           # Latitude/longitude types
  permission_handler: ^11.4.0 # Runtime permissions
  shared_preferences: ^2.3.3  # Local storage for theme/auth
  webview_flutter: ^4.10.0   # Camera / web content
```

---

## 🔧 Configuration

### Firebase Database Rules (Development)
```json
{
  "rules": {
    ".read": true,
    ".write": true
  }
}
```
> ⚠️ **Important:** Update database rules before production deployment.

### Android Permissions
The app requests the following permissions:
- `ACCESS_FINE_LOCATION` — GPS tracking
- `ACCESS_COARSE_LOCATION` — Network-based location
- `INTERNET` — Firebase & API connectivity
- `CAMERA` — Container camera feed

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

## 👤 Author

**Himalhansaka99-bit**

[![GitHub](https://img.shields.io/badge/GitHub-himalhansaka99--bit-181717?style=flat-square&logo=github)](https://github.com/himalhansaka99-bit)

---

<div align="center">

Made with ❤️ using Flutter & Firebase

⭐ Star this repo if you found it helpful!

</div>
