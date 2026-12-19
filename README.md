# Questify

**Questify** (*Quest Your Future*) adalah aplikasi mobile berbasis **Flutter** bergaya RPG untuk membantu mahasiswa dan pemula IT mengeksplorasi jalur karier melalui peta misi bertahap, studi kasus (*Challenges*), sistem koin & toko karakter (*Shop*), serta lencana pencapaian (*Achievements*).

---

## Fitur Utama

- **Splash Screen Interaktif**: Animasi masuk berlapis dengan logo *Questify*, 6 karakter hero, bintang berkilau, efek *slow-down* loading bar realistis dengan jeda di ~50% dan ~75%, serta tombol **`PLAY`** bergaya 3D.
- **5 Jalur Profesi IT** (masing-masing **15 misi** di **5 arena**):
  1. **UI/UX Designer** (`UI/UX`)
  2. **Programmer** (`DEV`)
  3. **Data Analyst** (`DATA`)
  4. **Cybersecurity** (`SEC`)
  5. **QA Engineer** (`QA`)
- **Peta Misi & Quiz Arena**: Selesaikan materi dan kuis di tiap arena untuk membuka misi berikutnya, naik level, dan mendapatkan **koin**.
- **Challenges (Studi Kasus)**: Kerjakan proyek nyata per arena, centang checklist kebutuhan, simpan tautan hasil, dan dapatkan bonus **+50 koin**.
- **Shop (Toko Karakter)**: Pengguna baru mulai dengan **1 karakter gratis (Elf)** dan **50 koin awal**. Kumpulkan koin untuk membuka 5 hero lainnya:
  - **Knight** (`120 koin`)
  - **Paladin** (`180 koin`)
  - **Captain** (`240 koin`)
  - **Wizard** (`300 koin`)
  - **Ninja** (`360 koin`)
- **Achievements**: 8 lencana pencapaian yang otomatis melacak progres misi, challenge, koleksi hero, dan saldo koin.
- **Glassmorphic Navbar**: Navigasi bawah menempel bergaya kaca buram dengan 4 menu (**Challenges • Misi • Achieve • Shop**).
- **Penyimpanan Lokal**: Progres profil, misi, koin, dan karakter tersimpan otomatis menggunakan `shared_preferences`.

---

## Palette Warna

Diambil langsung dari tema visual *Questify Splash Screen* ([`lib/theme/app_colors.dart`](lib/theme/app_colors.dart)):

| Nama | Hex | Penggunaan |
|---|---|---|
| Violet Quest | `#6941E2` | Warna utama & aksen aktif |
| Hero Blue | `#366BE5` | Warna sekunder & gradasi langit |
| Aqua Spark | `#04D6D3` | Highlight & aksen segar |
| Quest Gold | `#FCD21D` / `#F5B700` | Koin, reward, & tombol utama splash |
| Meadow Green | `#16A34A` | Status selesai & sukses |
| Background | `#F2F7FF` | Kanvas aplikasi cerah |

---

## Prasyarat

- **Flutter SDK** (`^3.13.5`) & Dart
- **Google Chrome** (untuk preview web + `device_preview`) atau **Perangkat Android / Emulator**
- **Git**

---

## Cara Menjalankan Proyek

1. **Clone repositori** (atau tarik perubahan terbaru jika sudah punya):
   ```powershell
   git clone <url-repo>
   cd UAS_Pemro
   ```
   *(Untuk sinkronisasi perubahan teman: `git pull`)*

2. **Install dependencies:**
   ```powershell
   flutter pub get
   ```

3. **Jalankan di Chrome** *(langsung terbuka dalam bingkai iPhone 16 via `device_preview`)*:
   ```powershell
   flutter run -d chrome
   ```

4. **Jalankan di HP Android fisik (opsional):**
   ```powershell
   flutter devices
   flutter run -d <id_perangkat>
   ```

---

## Shortcut Saat Development

Tekan langsung di terminal tempat `flutter run` sedang aktif:

| Tombol | Fungsi |
|---|---|
| `r` | **Hot Reload** — terapkan perubahan UI, warna, teks, & layout secara cepat |
| `R` | **Hot Restart** — ulang state awal / putar ulang animasi Splash Screen |
| `v` | Buka **Flutter DevTools** (ganti model HP di tab `device_preview`, orientasi, text scale, dll.) |
| `q` | Hentikan aplikasi |

> **Catatan:** Jika baru melakukan `git pull` yang menambah paket (`pubspec.yaml`) atau file aset baru di `assets/`, jalankan ulang **`flutter pub get`** lalu **`flutter run -d chrome`** (bukan hanya Hot Reload).

---

## Struktur Folder Utama

```text
assets/
  images/
    heroes/          # 6 karakter hero versi tegak (512x512 PNG)
    nav/             # 4 ikon 3D navbar (Challenges, Misi, Achieve, Shop)
    splash/          # Logo, 6 karakter splash, semak, kastil, bukit, bintang, dll.
lib/
  data/
    professions/     # Daftar misi & kuis untuk 5 profesi IT
    arena_themes.dart
    initial_data.dart
  models/            # Model Mission, UserProfile, PostmortemItem
  screens/           # Splash, Onboarding, Home, Misi, Challenges, Achieve, Shop, dll.
  services/          # StorageService (SharedPreferences)
  theme/             # AppColors & AppTheme (Questify palette)
  widgets/           # PlayfulBottomNav, IllustratedCharacter, QuestifyPrimaryButton, dll.
```

---

## Verifikasi Kode

Untuk memastikan tidak ada error atau warning:

```powershell
flutter analyze
```

---

## Catatan Keamanan

- File environment/rahasia (`.env`, `.env.*`, `*.env`) sudah diblokir di `.gitignore` agar tidak pernah ter-commit ke repositori.
- Folder `.agents/` ditandai `linguist-vendored` dan `linguist-detectable=false` di `.gitattributes` agar tidak mendominasi statistik bahasa di GitHub.
