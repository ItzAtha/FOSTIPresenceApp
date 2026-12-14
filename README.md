# 📱 FOSTIPresenceApp

[![Bahasa Indonesia](https://img.shields.io/badge/Bahasa-Indonesia-red?style=flat-square)](README.md)
[![English](https://img.shields.io/badge/Language-English-blue?style=flat-square)](README_EN.md)
[![Flutter](https://img.shields.io/badge/Flutter-Android-02569B?style=flat-square&logo=flutter)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-GPLv3-green?style=flat-square)](LICENSE)
[![Architecture diagram](https://gitdiagram.com/diagram-badge.svg)](https://gitdiagram.com/itzatha/fostipresenceapp?utm_source=readme&utm_medium=badge)

**FOSTIPresenceApp** adalah aplikasi mobile berbasis **Flutter (Android)** untuk manajemen presensi organisasi dan acara secara modern. Aplikasi ini terintegrasi langsung dengan perangkat keras **ESP32** melalui **Bluetooth Low Energy (BLE)**, mendukung pencatatan multi-mode, pengelolaan data anggota dan acara, serta rekapitulasi kehadiran otomatis.

---

## 📑 Daftar Isi

* [Ekosistem Repositori](#-ekosistem-repositori)
* [Fitur Utama](#-fitur-utama)
* [Arsitektur &amp; Tech Stack](#-arsitektur--tech-stack)
* [Struktur Direktori](#-struktur-direktori)
* [Prasyarat](#-prasyarat)
* [Instalasi &amp; Menjalankan Aplikasi](#-instalasi--menjalankan-aplikasi)
* [Pengujian (Testing)](#-pengujian-testing)
* [Manajemen Aset &amp; Ikon](#-manajemen-aset--ikon)
* [Kontribusi](#-kontribusi)
* [Catatan Perubahan (Changelog)](#-catatan-perubahan-changelog)
* [Lisensi](#-lisensi)

---

## 🔗 Ekosistem Repositori

Proyek ini merupakan bagian dari arsitektur *polyrepo* yang terdiri dari tiga repositori terpisah:

| Komponen            | Teknologi                            | Repositori                                                                                      |
|:--------------------|:-------------------------------------|:------------------------------------------------------------------------------------------------|
| **Firmware IoT**    | ESP32 (PlatformIO)                   | [`itzatha/fostipresence`](https://github.com/itzatha/fostipresence)                             |
| **Aplikasi Mobile** | Flutter (Android), BLE               | [`itzatha/fostipresenceapp`](https://github.com/itzatha/fostipresenceapp)                       |
| **Backend API**     | Node.js, Express, TypeScript, Prisma | [`airlanggapradana/fosti_presensi_api`](https://github.com/airlanggapradana/fosti_presensi_api) |

```text
[ESP32 Hardware] <--(Bluetooth Low Energy / BLE)--> [FOSTIPresenceApp (Android)] <--(REST API)--> [Backend Express + TS]
```

---

## ✨ Fitur Utama

* **Integrasi ESP32 via BLE & Background Service:** Pemindaian, koneksi, dan mendengarkan aliran data (*stream*) dari perangkat ESP32 secara *real-time*, termasuk dukungan layanan latar belakang (*background service*).
* **Multi-Mode Presensi:** Mendukung berbagai skenario pencatatan kehadiran:
    * Presensi BPHI
    * Presensi Panitia (*Committee*)
    * Presensi Peserta (*Participant*)
    * Presensi Manual (Izin & Alpa)
* **Manajemen Acara & Rekapitulasi:** Pembuatan dan pengelolaan daftar acara, pencatatan log kehadiran (*event logs*), serta pembuatan rekapitulasi acara otomatis.
* **Manajemen Anggota & Integrasi Excel:** Pendaftaran anggota baru, pencarian/penyaringan anggota (*member filter*), unggah data massal dari file Excel untuk mempermudah dalam memasukkan NIM saat daftar, serta pratinjau (*viewer*) data Excel langsung di aplikasi.
* **Multi-Bahasa & Tema Adaptif:** Mendukung Bahasa Indonesia (`id`) dan Bahasa Inggris (`en`), serta mode tampilan Terang (*Light Mode*) dan Gelap (*Dark Mode*).
* **Pusat Bantuan (FAQ) & Legalitas:** Halaman FAQ interaktif berbasis Markdown (panduan presensi, pendaftaran anggota, dan unggah Excel), serta halaman *Privacy Policy* dan *Terms of Service*.

---

## 🛠 Arsitektur & Tech Stack

* **Framework:** Flutter (Target platform: **Android**)
* **SDK Version Manager:** FVM (`.fvmrc`)
* **Build System:** Gradle Kotlin DSL (`build.gradle.kts`)
* **Arsitektur Kode:** *Feature-First* & *Shared/Core Layers*
* **Navigasi:** *Multi-branch Routing* (`home`, `event`, `member`, `setting`)
* **Penyimpanan:** `DatabaseManager (API)` & `PreferencesService (Penyimpanan Lokal)`
* **Konektivitas:** Bluetooth Low Energy (`BleService`) & Cek Konektivitas Jaringan

### Diagram Arsitektur

[![Architecture diagram of itzatha/fostipresenceapp](https://gitdiagram.com/itzatha/fostipresenceapp/diagram.png)](https://gitdiagram.com/itzatha/fostipresenceapp?utm_source=readme&utm_medium=picture)

---

## 📂 Struktur Direktori

```text
fostipresenceapp/
├── android/                    # Konfigurasi native Android (Gradle Kotlin DSL & Manifest)
├── assets/
│   ├── faq/                    # Konten FAQ dalam format Markdown (ID & EN)
│   ├── legality/               # Dokumen Privacy Policy & Terms of Service
│   ├── translations/           # File lokalisasi (id.json & en.json)
│   └── *.png                   # Ikon aplikasi, mode presensi, dan ESP32
├── lib/
│   ├── core/                   # Konstanta (warna, rute, ukuran), tema (dark/light), & utilitas
│   │   └── utils/              # Debouncer, string similarity, factory rekap & data anggota
│   ├── features/
│   │   ├── dashboard/          # Fitur utama (views, widgets, models, enum, FAQ viewer)
│   │   └── legality/           # Halaman Privacy Policy & Terms of Service
│   ├── manager/                # Pengelola database (api)
│   ├── routes/                 # Konfigurasi router & cabang navigasi (home, event, member, setting)
│   ├── shared/
│   │   ├── models/             # Model data (Event, EventLog, Member)
│   │   ├── provider/           # State management / Notifiers (events, logs, members)
│   │   └── service/            # BleService, AppBackgroundService, Preferences, StreamListener
│   ├── app.dart                # Konfigurasi root widget aplikasi
│   └── main.dart               # Entry point aplikasi
├── test/                       # Unit tests (utils, models) & Widget tests (cards)
├── .fvmrc                      # Konfigurasi versi Flutter SDK (FVM)
├── CHANGELOG.md                # Riwayat perubahan versi aplikasi
├── flutter_launcher_icons.yaml # Konfigurasi generator ikon launcher
└── pubspec.yaml                # Daftar dependensi dan aset proyek
```


## 📋 Prasyarat

Sebelum menjalankan proyek ini secara lokal, pastikan perangkat Anda telah terinstal:

* [FVM (Flutter Version Management)](https://fvm.app/) *(sangat disarankan agar versi Flutter sesuai dengan `.fvmrc`)*
* [Android Studio](https://developer.android.com/studio) / Android SDK & JDK yang kompatibel
* Perangkat Android fisik *(disarankan untuk menguji fitur Bluetooth Low Energy / BLE dengan ESP32)*

---

## 🚀 Instalasi & Menjalankan Aplikasi

### 1. Kloning Repositori

```bash
git clone https://github.com/itzatha/fostipresenceapp.git
cd fostipresenceapp
```

### 2. Sinkronisasi Versi Flutter & Instal Dependensi

Jika Anda menggunakan **FVM**:

```bash
fvm use
fvm flutter pub get
```

*(Jika tidak menggunakan FVM, pastikan versi Flutter lokal Anda sesuai dengan `.fvmrc`, lalu jalankan `flutter pub get`.)*

### 3. Menjalankan Aplikasi

Hubungkan perangkat Android (dengan *USB Debugging* aktif) atau jalankan emulator, lalu eksekusi:

```bash
fvm flutter run
```

### 4. Build APK Rilis

```bash
fvm flutter build apk --release
```

> ⚠️ **Catatan Izin Android:** Aplikasi ini memerlukan izin **Bluetooth (Scan & Connect)**, **Lokasi** (untuk pemindaian BLE pada versi Android tertentu), serta izin **Foreground/Background Service** agar koneksi dengan ESP32 tetap stabil.

---

## 🧪 Pengujian (Testing)

Proyek ini dilengkapi dengan *unit test* (utilitas dan model) serta *widget test* di dalam direktori `test/`. Jalankan seluruh pengujian dengan perintah:

```bash
# Menjalankan semua test
fvm flutter test

# Menjalankan analisis statis (linter)
fvm flutter analyze
```

---

## 🎨 Manajemen Aset & Ikon

* **Memperbarui Ikon Aplikasi:** Konfigurasi ikon tersimpan di `flutter_launcher_icons.yaml`. Setelah mengganti `assets/app-icon.png`, jalankan:
  ```bash
  fvm dart run flutter_launcher_icons
  ```
* **Menambah/Mengubah Terjemahan:** Edit file `assets/translations/id.json` dan `assets/translations/en.json` secara berpasangan.

---

## 🤝 Kontribusi

Kontribusi dari siapa pun sangat kami hargai! Jika Anda ingin menambahkan fitur baru, memperbaiki bug, atau menambahkan *service*/model baru, silakan baca panduan lengkap mengenai alur *branching*, standar penulisan kode, serta **peta penempatan file** di [CONTRIBUTING.md](CONTRIBUTING.md).

---

## 📝 Catatan Perubahan (Changelog)

Lihat riwayat rilis, penambahan fitur, dan perbaikan bug selengkapnya pada file [CHANGELOG.md](CHANGELOG.md).

---

## 📄 Lisensi

Proyek ini dilisensikan di bawah ketentuan yang tercantum pada file [LICENSE](LICENSE).
