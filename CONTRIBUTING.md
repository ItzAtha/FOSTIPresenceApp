# 🤝 Panduan Kontribusi — FOSTIPresenceApp

[![Bahasa Indonesia](https://img.shields.io/badge/Bahasa-Indonesia-red?style=flat-square)](CONTRIBUTING.md)
[![English](https://img.shields.io/badge/Language-English-blue?style=flat-square)](CONTRIBUTING_EN.md)

Terima kasih telah tertarik untuk berkontribusi pada **FOSTIPresenceApp**! Panduan ini dibuat agar seluruh kontributor mengikuti struktur arsitektur, konvensi penamaan, dan alur kerja yang konsisten.

---

## 📑 Daftar Isi
* [Alur Kerja Kontribusi (Git Flow)](#-alur-kerja-kontribusi-git-flow)
* [Panduan Penempatan File (Arsitektur)](#-panduan-penempatan-file-arsitektur)
* [Standar Penulisan Kode & Aset](#-standar-penulisan-kode--aset)
* [Format Pesan Commit](#-format-pesan-commit)
* [Checklist Sebelum Pull Request](#-checklist-sebelum-pull-request)

---

## 🔀 Alur Kerja Kontribusi (Git Flow)

1. **Fork** repositori ini (jika Anda kontributor eksternal) atau buat *branch* baru langsung dari `main`/`develop`.
2. **Gunakan penamaan branch yang jelas:**
   * Fitur baru: `feat/nama-fitur` (contoh: `feat/export-pdf-recap`)
   * Perbaikan bug: `fix/nama-bug` (contoh: `fix/ble-reconnect-timeout`)
   * Dokumentasi: `docs/nama-dokumen` (contoh: `docs/update-contributing`)
   * Refactoring: `refactor/nama-modul` (contoh: `refactor/database-manager`)
3. **Pastikan versi Flutter sesuai** dengan menjalankan `fvm use` sebelum mulai *coding*.
4. **Ajukan Pull Request (PR)** dengan deskripsi perubahan yang jelas, tangkapan layar (*screenshot*) jika mengubah UI, serta tautan ke *Issue* terkait (jika ada).

---

## 📂 Panduan Penempatan File (Arsitektur)

Gunakan tabel berikut sebagai acuan saat menambahkan file atau fitur baru agar struktur kode tetap rapi dan modular:

| Kebutuhan Kontribusi                               | Lokasi Folder                                        | Konvensi Penamaan & Catatan                                                                                                |
|:---------------------------------------------------|:-----------------------------------------------------|:---------------------------------------------------------------------------------------------------------------------------|
| **Service global** (BLE, API, storage, background) | `lib/shared/service/`                                | Akhiri dengan `*_service.dart` (contoh: `ble_service.dart`, `preferences_service.dart`)                                    |
| **Manajer database / orkestrator inti**            | `lib/manager/`                                       | Akhiri dengan `*_manager.dart` (contoh: `database_manager.dart`)                                                           |
| **Model data global** (dipakai lintas fitur)       | `lib/shared/models/`                                 | Akhiri dengan `*_model.dart` (contoh: `member_model.dart`, `event_model.dart`)                                             |
| **Model khusus satu fitur** (filter/DTO lokal)     | `lib/features/<fitur>/models/`                       | Contoh: `lib/features/dashboard/models/member_filter.dart`                                                                 |
| **State management / Notifier**                    | `lib/shared/provider/`                               | Akhiri dengan `*_notifier.dart` (contoh: `events_notifier.dart`, `members_notifier.dart`)                                  |
| **Halaman baru (Screen/View)**                     | `lib/features/<fitur>/views/`                        | Akhiri dengan `*_page.dart`; jika berada di dashboard, ekspor juga di `lib/features/dashboard_pages_views.dart`            |
| **Komponen UI reusable dalam fitur**               | `lib/features/<fitur>/widgets/`                      | Akhiri dengan `*_widget.dart` (contoh: `event_card_widget.dart`, `member_card_widget.dart`)                                |
| **Enum khusus fitur**                              | `lib/features/<fitur>/enum/`                         | Contoh: `dialog_acceptance.dart`                                                                                           |
| **Rute & navigasi baru**                           | `lib/core/constants/app_routes.dart` & `lib/routes/` | Tambahkan konstanta path di `app_routes.dart`, lalu daftarkan pada cabang di `lib/routes/branches/` atau `app_router.dart` |
| **Utilitas, helper, atau factory**                 | `lib/core/utils/`                                    | Contoh: `debouncer.dart`, `events_recap_factory.dart`, `members_data_factory.dart`                                         |
| **Konstanta warna, ukuran, tema**                  | `lib/core/constants/` & `lib/core/theme/`            | Pastikan perubahan warna mendukung kedua tema (`light_mode.dart` dan `dark_mode.dart`)                                     |
| **Teks UI baru (Lokalisasi)**                      | `assets/translations/`                               | **Wajib** tambahkan key yang sama pada `id.json` **dan** `en.json`                                                         |
| **Konten FAQ baru**                                | `assets/faq/` & `lib/features/dashboard/views/faq/`  | Buat pasangan file Markdown `*_ID.md` dan `*_EN.md` beserta halaman *viewer*-nya                                           |
| **Unit test & Widget test**                        | `test/core/utils/`, `test/models/`, `test/widgets/`  | Samakan struktur dengan `lib/` dan akhiri dengan `*_test.dart`                                                             |

---

## 📏 Standar Penulisan Kode & Aset

* **Linter & Formatting:** Ikuti seluruh aturan di `analysis_options.yaml`. Selalu format kode menggunakan `fvm dart format .` sebelum melakukan *commit*.
* **Jangan Hardcode Teks UI:** Seluruh teks yang tampil ke pengguna harus menggunakan sistem lokalisasi (`assets/translations/`).
* **Dukungan Tema:** Hindari penggunaan warna statis (seperti `Colors.white` atau `Colors.black`) secara langsung di widget; gunakan `Theme.of(context)` atau konstanta di `lib/core/constants/app_colors.dart` agar tampilan tetap konsisten di *Light Mode* dan *Dark Mode*.
* **Pengujian:** Setiap penambahan *model*, *utility*, atau *widget* kompleks sangat disarankan disertai *unit test* / *widget test* di direktori `test/`.

---

## 💬 Format Pesan Commit

Proyek ini menggunakan standar **[Conventional Commits](https://www.conventionalcommits.org/)** agar riwayat *commit* mudah dibaca dan mempermudah pembaruan `CHANGELOG.md`:

```text
<tipe>(<lingkup opsional>): <deskripsi singkat>
```

**Tipe yang umum digunakan:**
* `feat`: Penambahan fitur baru (contoh: `feat(ble): tambah auto-reconnect esp32`)
* `fix`: Perbaikan bug (contoh: `fix(excel): perbaiki parsing kolom kosong`)
* `docs`: Perubahan dokumentasi (contoh: `docs: tambah panduan kontribusi`)
* `refactor`: Perubahan struktur kode tanpa mengubah perilaku fitur
* `test`: Penambahan atau perbaikan pengujian
* `chore`: Pemeliharaan build, dependensi, atau konfigurasi (contoh: `chore: update versi flutter di .fvmrc`)

---

## ✅ Checklist Sebelum Pull Request

Pastikan seluruh poin berikut sudah terpenuhi sebelum mengajukan PR:

- [ ] Kode sudah ditempatkan sesuai [Panduan Penempatan File](#-panduan-penempatan-file-arsitektur).
- [ ] Format kode sudah rapi (`fvm dart format .`).
- [ ] Tidak ada *warning* atau *error* dari linter (`fvm flutter analyze`).
- [ ] Seluruh pengujian lulus tanpa gagal (`fvm flutter test`).
- [ ] Jika ada teks UI atau FAQ baru, kedua bahasa (`id` dan `en`) sudah diperbarui.
- [ ] Tampilan sudah diuji pada **Light Mode** dan **Dark Mode**.