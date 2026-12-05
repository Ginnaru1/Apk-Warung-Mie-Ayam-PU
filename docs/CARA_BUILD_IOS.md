# Cara Build & Pasang di iPhone

Aplikasi ini sudah punya folder `ios/` dan siap di-build, **tetapi build iOS
hanya bisa dilakukan di macOS** (Xcode). Ini aturan Apple, bukan keterbatasan
Flutter — tidak ada cara membangun aplikasi iOS dari Windows.

## Opsi membangun

| Opsi | Biaya | Cocok untuk |
|---|---|---|
| Mac/MacBook (milik sendiri/pinjam) | gratis | paling langsung |
| Mac cloud (MacinCloud, MacStadium) | ±$1/jam | punya PC Windows |
| GitHub Actions `macos-latest` | gratis (repo publik) | build IPA otomatis |
| Codemagic | ada tier gratis | CI khusus Flutter |

## Langkah di Mac

```bash
# 1. Pasang Flutter untuk macOS
#    https://docs.flutter.dev/get-started/install/macos

# 2. Salin folder proyek D:\Ai\PPL ke Mac, lalu:
cd kasir_mie_ayam
flutter pub get
cd ios && pod install && cd ..
open ios/Runner.xcworkspace     # buka di Xcode
```

### Jalankan di Simulator (tanpa akun Apple)
1. Xcode → pilih simulator iPhone di bagian atas.
2. Tekan tombol ▶ Run.

### Pasang di iPhone sungguhan
1. Colok iPhone, pilih perangkatnya di Xcode.
2. Xcode → **Runner** → tab **Signing & Capabilities**.
3. Centang **Automatically manage signing**, pilih **Team** (Apple ID Anda).
4. Kalau bundle id bentrok, ubah `com.kasirwarung.kasirMieAyam` jadi unik,
   misalnya `com.namakamu.kasirmieayam`.
5. Tekan ▶ Run.
6. Di iPhone: **Pengaturan → Umum → VPN & Manajemen Perangkat** →
   percayai developer Anda.

**Apple ID gratis**: aplikasi jalan, tetapi kedaluwarsa **7 hari**
(harus install ulang). Untuk permanen/TestFlight perlu
Apple Developer Program ($99/tahun).

## Yang sudah disiapkan di proyek ini

| Item | Nilai |
|---|---|
| Minimum iOS | 15.0 |
| Bundle ID | `com.kasirwarung.kasirMieAyam` |
| Nama tampilan | Kasir Mie Ayam |
| Orientasi | Portrait + Landscape (agar mode dua panel kasir bisa dipakai) |
| `UIFileSharingEnabled` | aktif — file backup JSON bisa diakses lewat aplikasi Files |
| `LSSupportsOpeningDocumentsInPlace` | aktif — file backup bisa dibuka langsung dari Files |
| `ITSAppUsesNonExemptEncryption` | false — tidak ada enkripsi non-standar (mempercepat review App Store) |

## Catatan kompatibilitas

Semua paket yang dipakai mendukung iOS:
`sqflite`, `provider`, `intl`, `fl_chart`, `crypto`, `shared_preferences`,
`pdf`, `printing`, `share_plus`, `path_provider`, `file_picker`.

Tampilan: di iPhone portrait, layar Kasir otomatis memakai satu panel +
tombol "Lihat Pesanan". Kalau iPhone diputar landscape dan lebarnya ≥ 700 dp
(misalnya iPhone Pro Max), tampilan dua panel aktif.

## Kalau muncul error

Kirim pesan error-nya. Yang paling sering:
- **`pod install` gagal** → jalankan `cd ios && pod repo update && pod install`
- **minimum iOS terlalu rendah** untuk sebuah pod → naikkan
  `platform :ios, '15.0'` di `ios/Podfile` dan
  `IPHONEOS_DEPLOYMENT_TARGET` di Xcode
- **bundle id bentrok** → ganti di Signing & Capabilities
