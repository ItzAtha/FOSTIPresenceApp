# 📱 FOSTIPresenceApp

[![Bahasa Indonesia](https://img.shields.io/badge/Bahasa-Indonesia-red?style=flat-square)](README.md)
[![English](https://img.shields.io/badge/Language-English-blue?style=flat-square)](README_EN.md)
[![Flutter](https://img.shields.io/badge/Flutter-Android-02569B?style=flat-square&logo=flutter)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-GPLv3-green?style=flat-square)](LICENSE)
[![Architecture diagram](https://gitdiagram.com/diagram-badge.svg)](https://gitdiagram.com/itzatha/fostipresenceapp?utm_source=readme&utm_medium=badge)

**FOSTIPresenceApp** is a **Flutter (Android)** mobile application designed for modern organization and event attendance management. It integrates directly with **ESP32** hardware via **Bluetooth Low Energy (BLE)**, supporting multimode attendance recording, member and event management, and automated event recaps.

---

## 📑 Table of Contents
* [Repository Ecosystem](#-repository-ecosystem)
* [Key Features](#-key-features)
* [Architecture & Tech Stack](#-architecture--tech-stack)
* [Directory Structure](#-directory-structure)
* [Prerequisites](#-prerequisites)
* [Installation & Running the App](#-installation--running-the-app)
* [Testing](#-testing)
* [Assets & Launcher Icons](#-assets--launcher-icons)
* [Contributing](#-contributing)
* [Changelog](#-changelog)
* [License](#-license)

---

## 🔗 Repository Ecosystem
This project is part of a *polyrepo* architecture consisting of three separate repositories:

| Component        | Technology                           | Repository                                                                                      |
|:-----------------|:-------------------------------------|:------------------------------------------------------------------------------------------------|
| **IoT Firmware** | ESP32 (PlatformIO)                   | [`itzatha/fostipresence`](https://github.com/itzatha/fostipresence)                             |
| **Mobile App**   | Flutter (Android), BLE               | [`itzatha/fostipresenceapp`](https://github.com/itzatha/fostipresenceapp)                       |
| **Backend API**  | Node.js, Express, TypeScript, Prisma | [`airlanggapradana/fosti_presensi_api`](https://github.com/airlanggapradana/fosti_presensi_api) |

```text
[ESP32 Hardware] <--(Bluetooth Low Energy / BLE)--> [FOSTIPresenceApp (Android)] <--(REST API)--> [Backend Express + TS]
```

---

## ✨ Key Features
* **ESP32 BLE Integration & Background Service:** Scan, connect, and listen to real-time data streams from ESP32 devices, supported by an active background service.
* **Multi-Mode Attendance:** Supports multiple attendance scenarios:
   * BPHI Attendance
   * Committee Attendance
   * Participant Attendance
   * Manual Attendance (Permission & Alpha)
* **Event Management & Recaps:** Create and manage events, record attendance logs, and generate automated event recaps.
* **Member Management & Excel Integration:** Register members, filter/search member records, upload bulk data from Excel files to make it easier to enter student ID numbers when registering, and preview Excel files directly inside the app.
* **Multi-Language & Adaptive Theme:** Full localization support for Indonesian (`id`) and English (`en`), along with Light and Dark themes.
* **Interactive FAQ & Legality:** Markdown-powered FAQ guides (attendance, member registration, and Excel upload), plus dedicated Privacy Policy and Terms of Service pages.

---

## 🛠 Architecture & Tech Stack
* **Framework:** Flutter (Target platform: **Android**)
* **SDK Version Manager:** FVM (`.fvmrc`)
* **Build System:** Gradle Kotlin DSL (`build.gradle.kts`)
* **Code Architecture:** Feature-First & Shared/Core Layers
* **Navigation:** Multi-branch Routing (`home`, `event`, `member`, `setting`)
* **Storage:** `DatabaseManager (API)` & `PreferencesService (Local Storage)`
* **Connectivity:** Bluetooth Low Energy (`BleService`) & Network Connectivity Utilities

### Architecture Diagram

[![Architecture diagram of itzatha/fostipresenceapp](https://gitdiagram.com/itzatha/fostipresenceapp/diagram.png)](https://gitdiagram.com/itzatha/fostipresenceapp?utm_source=readme&utm_medium=picture)

---

## 📂 Directory Structure
```text
fostipresenceapp/
├── android/                    # Android native config (Gradle Kotlin DSL & Manifest)
├── assets/
│   ├── faq/                    # Markdown FAQ files (ID & EN)
│   ├── legality/               # Privacy Policy & Terms of Service Markdown files
│   ├── translations/           # Localization files (id.json & en.json)
│   └── *.png                   # App icon, presence mode icons, and ESP32 icon
├── lib/
│   ├── core/                   # Constants (colors, routes, sizes), themes, & utilities
│   │   └── utils/              # Debouncer, string similarity, recap & member data factories
│   ├── features/
│   │   ├── dashboard/          # Main features (views, widgets, models, enum, FAQ viewers)
│   │   └── legality/           # Privacy Policy & Terms of Service views
│   ├── manager/                # Local database manager (database_manager.dart)
│   ├── routes/                 # App router & navigation branches (home, event, member, setting)
│   ├── shared/
│   │   ├── models/             # Data models (Event, EventLog, Member)
│   │   ├── provider/           # State management / Notifiers (events, logs, members)
│   │   └── service/            # BleService, AppBackgroundService, Preferences, StreamListener
│   ├── app.dart                # Root application widget configuration
│   └── main.dart               # Application entry point
├── test/                       # Unit tests (utils, models) & Widget tests (cards)
├── .fvmrc                      # Flutter SDK version lock (FVM)
├── CHANGELOG.md                # Application release history
├── flutter_launcher_icons.yaml # Launcher icon generator configuration
└── pubspec.yaml                # Project dependencies and asset declarations
```

---

## 📋 Prerequisites
Before running this project locally, ensure you have the following installed:
* [FVM (Flutter Version Management)](https://fvm.app/) *(strongly recommended to match `.fvmrc`)*
* [Android Studio](https://developer.android.com/studio) / Android SDK & compatible JDK
* A physical Android device *(recommended for testing Bluetooth Low Energy / BLE with ESP32)*

---

## 🚀 Installation & Running the App

### 1. Clone the Repository
```bash
git clone https://github.com/itzatha/fostipresenceapp.git
cd fostipresenceapp
```

### 2. Sync Flutter Version & Install Dependencies
If using **FVM**:
```bash
fvm use
fvm flutter pub get
```
*(Without FVM, ensure your local Flutter version matches `.fvmrc`, then run `flutter pub get`.)*

### 3. Run the Application
Connect your Android device (with *USB Debugging* enabled) or start an emulator, then run:
```bash
fvm flutter run
```

### 4. Build Release APK
```bash
fvm flutter build apk --release
```

> ⚠️ **Android Permissions Note:** This app requires **Bluetooth (Scan & Connect)**, **Location** (for BLE scanning on certain Android versions), and **Foreground/Background Service** permissions to maintain a stable connection with the ESP32.

---

## 🧪 Testing
This repository includes unit tests (utilities and models) and widget tests located in the `test/` directory. Run all checks with:

```bash
# Run all tests
fvm flutter test

# Run static analysis (linter)
fvm flutter analyze
```

---

## 🎨 Assets & Launcher Icons
* **Updating Launcher Icons:** Icon configuration is managed in `flutter_launcher_icons.yaml`. After updating `assets/app-icon.png`, run:
  ```bash
  fvm dart run flutter_launcher_icons
  ```
* **Updating Translations:** Keep `assets/translations/id.json` and `assets/translations/en.json` synchronized when adding new keys.

---

## 🤝 Contributing
Contributions are always welcome! If you'd like to add new features, fix bugs, or create new services/models, please read our full branching workflow, coding standards, and **file placement guide** in [CONTRIBUTING_EN.md](CONTRIBUTING_EN.md).

---

## 📝 Changelog
See [CHANGELOG.md](CHANGELOG.md) for the full list of releases, new features, and bug fixes.

---

## 📄 License
This project is licensed under the terms specified in the [LICENSE](LICENSE) file.