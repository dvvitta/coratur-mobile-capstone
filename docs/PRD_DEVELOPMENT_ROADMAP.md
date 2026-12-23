# PRD — Sketchoo Development Roadmap

**Status:** Living document  
**Audience:** Coding agent dan developer  
**Product:** Sketchoo  
**Platform:** Android, iOS, Flutter Web, tablet, smartboard  
**Target user:** Anak usia 4–8 tahun, dengan dukungan orang tua/guru  
**Language:** Bahasa Indonesia  

---

## 1. Tujuan Dokumen

Dokumen ini menjadi sumber kerja utama agent untuk mengembangkan Sketchoo dari kondisi sekarang menuju aplikasi yang stabil, responsif, dan siap production.

Agent wajib:

1. Membaca dokumen ini sebelum mengubah code.
2. Menjaga logic existing yang sudah bekerja.
3. Mengubah code sesedikit mungkin.
4. Mengikuti struktur feature-based yang sudah ada.
5. Menjalankan `flutter analyze` dan test terkait setelah perubahan.
6. Tidak membuat data dummy baru jika repository/API nyata sudah tersedia.
7. Tidak mengubah, memindahkan, mengganti nama, atau mengedit asset terkunci.
8. Memastikan layout portrait, landscape, tablet, smartboard, dan web tidak overflow.

---

## 2. Kondisi Project Saat Ini

### 2.1 Stack

- Flutter/Dart.
- Feature-based architecture.
- Repository pattern.
- Named routes melalui `lib/app/app_router.dart`.
- State sederhana berbasis `StatefulWidget`, controller, repository, dan `ChangeNotifier` bila diperlukan.
- Dependency injection melalui `lib/app/app_dependencies.dart`.
- Theme global melalui `lib/core/theme/app_theme.dart`.

### 2.2 Struktur fitur

```text
lib/features/
├── authentication/
├── badges/
├── history/
├── home/
├── jelajah/
├── jelajah_cilik/
├── leaderboard/
├── main/
├── missions/
├── onboarding/
├── profile/
├── sketch_challenge/
├── sketch_to_story/
├── splash/
└── teacher/
```

### 2.3 Fitur yang sudah tersedia

- Splash.
- Onboarding.
- Login/register email.
- Google Sign-In.
- Forgot password.
- Verify email.
- Reset code.
- Home.
- Mission list.
- Leaderboard UI.
- History.
- Profile.
- Avatar picker.
- Classroom join.
- Sketch Challenge.
- Jelajah Cilik.
- Hitung Hewan.
- Kenali Huruf.
- Sketch-to-Story UI flow.
- Badge Collection UI.
- Flutter Web mobile-width preview.

### 2.4 Fitur yang masih mock atau belum selesai

- Session token belum persisten.
- Onboarding completion belum persisten.
- Badge masih memakai `MockBadgeRepository`.
- Leaderboard masih static/mock.
- Upload profile photo belum terhubung penuh.
- Sketch-to-Story upload masih TODO backend.
- Sketch-to-Story processing masih simulasi.
- Sketch-to-Story result/story masih fallback mock.
- Story sharing masih TODO.
- Teacher area masih placeholder.
- Beberapa mission masih snackbar, belum detail flow.
- Beberapa aktivitas Jelajah masih coming soon.
- Debug route masih terdaftar di route production.
- Build web release terhambat kompatibilitas `flutter_tts`.

---

## 3. Product Vision

Sketchoo mengubah aktivitas belajar anak dari konsumsi konten pasif menjadi aktivitas kreatif aktif:

```text
Anak memilih aktivitas
→ menggambar atau bermain
→ menerima feedback
→ menyelesaikan misi
→ memperoleh badge
→ menyimpan karya
→ mengubah gambar menjadi cerita
```

Prinsip produk:

- Visual-first.
- Teks pendek.
- Ikon konkret.
- Tombol besar.
- Feedback instan.
- Audio opsional.
- Satu aksi utama per layar.
- State loading, empty, error, retry harus jelas.
- Pengalaman inti konsisten pada semua ukuran layar.

---

## 4. Aturan Teknis Wajib

### 4.1 Asset

Asset existing bersifat locked/read-only.

Dilarang:

- Membuat ilustrasi pengganti tanpa permintaan.
- Mengedit asset existing.
- Mengubah nama file.
- Memindahkan asset.
- Menggunakan emoji sebagai pengganti asset.
- Hardcode path asset jika constant tersedia.

Gunakan:

```dart
AssetPaths.someAsset
```

bukan:

```dart
Image.asset('assets/images/some_asset.png')
```

Asset baru wajib:

1. Menggunakan nama jelas.
2. Didaftarkan di `pubspec.yaml`.
3. Ditambahkan ke `AssetPaths`.
4. Diuji loading-nya.
5. Tidak mengandung teks penting di area yang berpotensi ter-crop.

### 4.2 Architecture

Gunakan struktur berikut jika fitur baru membutuhkan data:

```text
features/<feature>/
├── models/
├── repositories/
├── controllers/
├── screens/
└── widgets/
```

Hindari:

- Logic API di widget.
- Business logic di `build()`.
- Satu file widget terlalu besar.
- Abstraction tanpa kebutuhan nyata.
- Factory/interface dengan satu implementasi tanpa alasan.
- `dynamic` untuk route arguments jika typed model dapat dipakai.

### 4.3 Navigation

- Named route tetap dikelola di `AppRouter`.
- Route arguments harus divalidasi.
- Jangan fallback diam-diam ke data mock saat argument wajib hilang.
- Debug/preview route tidak boleh aktif di production.
- Bottom navigation memakai index constant terpusat.
- Jangan membuat shell navigation baru untuk setiap feature.

### 4.4 Error handling

Setiap remote flow wajib punya:

```text
loading
success
empty
failure
retry
```

Error wajib:

- Ramah anak.
- Tidak membocorkan exception teknis.
- Mempunyai tombol retry jika relevan.
- Tidak kehilangan data karya.

---

## 5. Responsive Design System

### 5.1 Breakpoint

Gunakan ukuran ruang, bukan nama device.

```dart
abstract final class Breakpoints {
  static const compact = 600.0;
  static const landscapeCompact = 900.0;
  static const medium = 1024.0;
  static const wide = 1440.0;
}
```

Mode layout:

```text
compactPortrait
compactLandscape
expandedLandscape
```

Rules:

- Portrait HP: lebar < 600, tinggi > lebar.
- Landscape HP: lebar 600–899, lebar > tinggi.
- Tablet/smartboard: lebar >= 900.
- Wide screen: lebar >= 1440.

Jangan memakai `Orientation` saja.

### 5.2 Target viewport

Semua screen utama wajib diuji pada:

```text
320 × 640
360 × 800
375 × 812
390 × 844
412 × 917
640 × 360
667 × 375
844 × 390
1024 × 600
1280 × 800
1920 × 1080
```

### 5.3 Touch target

```text
HP: 48–56 logical px
Tablet: 56–64 logical px
Smartboard: 64–80 logical px
```

### 5.4 Layout rules

#### Portrait

- Padding horizontal sekitar 20 px.
- Satu kolom untuk konten utama.
- Floating bottom nav.
- Card mengikuti lebar tersedia.

#### Compact landscape

- Header lebih pendek.
- Vertical spacing dikurangi.
- Gunakan horizontal cards atau horizontal scroll.
- Jangan menumpuk banyak card tinggi.
- Bottom nav tidak boleh menutupi CTA.

#### Expanded landscape

- Gunakan dua kolom atau grid.
- Max content width 1280–1440 px.
- CTA dan font dapat diperbesar.
- Bottom nav boleh menjadi side navigation jika diperlukan.

---

## 6. Roadmap Pengembangan

# Phase 0 — Baseline dan stabilisasi

**Tujuan:** Mengetahui kondisi aman sebelum perubahan.

### Tasks

- [ ] Jalankan `flutter analyze`.
- [ ] Jalankan full `flutter test`.
- [ ] Catat baseline test pass/fail.
- [ ] Pastikan `git status` dipahami sebelum edit.
- [ ] Inventaris route aktif.
- [ ] Inventaris asset dan asset path.
- [ ] Identifikasi debug/preview route.
- [ ] Simpan hasil baseline di issue/PR.

### Done jika

- Baseline terdokumentasi.
- Tidak ada perubahan logic tanpa kebutuhan.
- Semua pekerjaan berikutnya dapat dibandingkan dengan baseline.

---

# Phase 1 — Responsive foundation

**Prioritas:** P0  
**Tujuan:** Satu codebase aman di portrait, landscape, tablet, smartboard, dan web.

### Tasks

- [ ] Rapikan `Breakpoints`.
- [ ] Buat layout mode selector terpusat.
- [ ] Gunakan `LayoutBuilder` dan `MediaQuery.sizeOf`.
- [ ] Refactor `ResponsivePageContainer` agar dipakai konsisten.
- [ ] Buat test overflow untuk semua viewport target.
- [ ] Pastikan `CuratorBottomNav` tidak menutup konten.
- [ ] Tentukan behavior nav pada landscape expanded.
- [ ] Audit fixed height pada semua screen.
- [ ] Audit fixed width pada semua screen.
- [ ] Audit text clipping dan text scaling.

### Screen order

1. Home.
2. Onboarding.
3. Auth.
4. Sketch Challenge.
5. Sketch-to-Story.
6. Jelajah.
7. History.
8. Profile.
9. Badges.
10. Leaderboard.

### Acceptance criteria

- Tidak ada overflow pada 12 viewport.
- Tidak ada tombol terpotong.
- Tidak ada modal keluar layar.
- Canvas tetap usable.
- Bottom nav tidak menutup konten.
- Layout landscape smartphone tidak dipaksa menjadi layout smartboard.

---

# Phase 2 — Home dynamic content

**Prioritas:** P0  
**Tujuan:** Mengubah kartu `Petualangan Hari ini` menjadi banner dinamis.

### Current location

```text
lib/features/home/widgets/home_adventure_card.dart
lib/features/home/screens/home_screen.dart
```

### Tasks

- [ ] Buat `HomeBanner` model.
- [ ] Buat `HomeBannerRepository` abstraction.
- [ ] Buat mock repository hanya untuk development/test.
- [ ] Buat remote repository contract.
- [ ] Buat `HomeBannerCard`.
- [ ] Tambahkan loading state.
- [ ] Tambahkan empty state.
- [ ] Tambahkan error state.
- [ ] Tambahkan retry.
- [ ] Tambahkan CTA destination.
- [ ] Tambahkan dynamic title/description/progress.
- [ ] Tambahkan active date jika backend mendukung.
- [ ] Buat test repository dan widget.

### Asset specification

```text
Design ratio: 1116 × 348
Recommended high-density: 2220 × 692
Runtime fit: BoxFit.cover
```

Safe zone:

```text
Kiri/kanan: minimal 144 px pada source 1116 px
Atas/bawah: minimal 96 px
```

Teks penting sebaiknya dirender oleh Flutter, bukan dibakar ke gambar.

### Acceptance criteria

- Banner mengikuti lebar parent.
- Rasio tidak pecah.
- Tidak crop CTA atau subject utama.
- Tap banner membuka destination yang benar.
- Data gagal tidak membuat Home blank.
- Banner aman pada portrait dan landscape.

---

# Phase 3 — Child usability layer

**Prioritas:** P0  
**Tujuan:** Anak memahami fungsi tanpa membaca banyak teks.

### Tasks

- [ ] Buat `AudioPromptButton`.
- [ ] State idle.
- [ ] State playing.
- [ ] State completed.
- [ ] State error.
- [ ] Gunakan `TtsService` yang sudah ada.
- [ ] Tambahkan mute setting.
- [ ] Tambahkan semantic label.
- [ ] Tambahkan visual feedback tap.
- [ ] Pastikan tidak autoplay berulang.
- [ ] Tambahkan ikon konkret pada CTA.
- [ ] Pendekkan teks tombol.
- [ ] Tambahkan empty/error copy ramah anak.

### Lokasi prioritas

1. Home banner.
2. Sketch-to-Story hero.
3. Sketch Challenge instruction.
4. Jelajah activity.

Jangan menambahkan speaker pada semua card sekaligus.

### Acceptance criteria

- Anak tahu tombol audio dapat ditekan.
- Audio tidak mengganggu CTA utama.
- TTS failure tidak membuat screen error.
- Visual playing terlihat jelas.
- Tombol memenuhi ukuran touch target.

---

# Phase 4 — Usability validation

**Prioritas:** P0  
**Tujuan:** Membuktikan navigasi dapat dipahami user target.

### Task test

1. Cari tempat menggambar.
2. Buat gambar menjadi cerita.
3. Cari permainan menghitung hewan.
4. Cari badge yang sudah didapat.
5. Cari tombol untuk mendengarkan instruksi.

### Metrics

- Task completion.
- Time to first correct tap.
- Wrong tap count.
- Moderator assistance count.
- Recognition rate.
- Retry count.
- Observed confusion.

### Rules

- Jangan memberi instruksi fungsi sebelum task.
- Jangan membuat angka hasil test jika belum diuji.
- Catat usia dan konteks test.
- Minta izin orang tua/wali.
- Blur wajah jika dokumentasi digunakan.

### Acceptance criteria

Target awal:

```text
Task completion >= 80%
First correct tap >= 80%
Wrong tap <= 1 per task
```

Target ini adalah target validasi, bukan hasil yang boleh diklaim tanpa data.

---

# Phase 5 — Sketch-to-Story product flow

**Prioritas:** P1  
**Tujuan:** Mengubah flow visual menjadi flow data nyata.

### Current gaps

- Upload belum terhubung backend.
- Processing masih simulasi.
- Story result masih mock/fallback.
- Share masih TODO.

### Tasks

- [ ] Definisikan upload API contract.
- [ ] Validasi MIME type.
- [ ] Validasi ukuran file.
- [ ] Compress image.
- [ ] Upload progress.
- [ ] Timeout.
- [ ] Retry.
- [ ] Cancellation.
- [ ] Processing status polling/event.
- [ ] Result data model.
- [ ] Story persistence.
- [ ] Audio story playback.
- [ ] Save story.
- [ ] Share setelah URL backend tersedia.
- [ ] Test permission denied.
- [ ] Test upload failure.
- [ ] Test processing failure.

### State machine

```text
idle
→ selecting
→ selected
→ uploading
→ processing
→ success
→ failure
→ retry
```

### Acceptance criteria

- Tidak ada hasil mock ketika backend aktif.
- User mendapat status proses yang jelas.
- Karya tidak hilang saat network gagal.
- Retry tidak mengirim upload ganda tanpa kontrol.
- Story dapat dibuka kembali dari History.

---

# Phase 6 — Real data and persistence

**Prioritas:** P1

## Session

File utama:

```text
lib/app/session_store.dart
```

Tasks:

- [ ] Persist token secara aman.
- [ ] Restore session saat splash.
- [ ] Handle expired token.
- [ ] Clear session saat logout.
- [ ] Test app restart.

## Onboarding

File utama:

```text
lib/features/onboarding/controllers/onboarding_controller.dart
```

Tasks:

- [ ] Simpan completion flag.
- [ ] Skip onboarding setelah selesai.
- [ ] Sediakan reset debug-only.

## Badge

- [ ] Remote badge repository.
- [ ] Dynamic progress.
- [ ] Dynamic earned date.
- [ ] Owned count nyata.
- [ ] Replace mock data melalui dependency injection.

## Leaderboard

- [ ] Remote repository.
- [ ] Loading/empty/error.
- [ ] Current user highlight.
- [ ] Avatar fallback.

## Profile photo

Files:

```text
lib/features/profile/services/profile_photo_uploader.dart
lib/features/profile/services/profile_photo_service.dart
```

Tasks:

- [ ] Upload.
- [ ] Compress.
- [ ] Validate.
- [ ] Persist URL.
- [ ] Cache local.
- [ ] Retry.

---

# Phase 7 — Feature completeness

**Prioritas:** P1/P2

### Missions

- [ ] Tap card membuka detail.
- [ ] Progress nyata.
- [ ] Mission completion.
- [ ] Reward.
- [ ] Empty/error/retry.

### History

- [ ] Filter karya.
- [ ] Detail karya.
- [ ] Delete confirmation.
- [ ] Story re-open.
- [ ] Broken image fallback.

### Jelajah

- [ ] Tandai aktivitas aktif/coming soon.
- [ ] Progress game.
- [ ] Reward.
- [ ] Mute music.
- [ ] Audio lifecycle.
- [ ] Retry state.

### Profile

- [ ] Stats dari user data.
- [ ] Parent gate untuk kontrol sensitif.
- [ ] Classroom join state.
- [ ] Logout state.

### Teacher

Jika belum masuk scope beta, tetap placeholder tetapi jangan tampil sebagai fitur selesai.

Jika masuk scope:

- [ ] Teacher auth.
- [ ] Class list.
- [ ] Student list.
- [ ] Progress.
- [ ] Assignment.
- [ ] Basic report.

---

# Phase 8 — Production hardening

**Prioritas:** P1

### Routes

- [ ] Hapus debug route dari production.
- [ ] Hapus preview route dari production.
- [ ] Validasi typed route arguments.
- [ ] Test route completeness.
- [ ] Test back stack.

### Mock isolation

- [ ] Mock hanya aktif di development/test.
- [ ] Production dependency graph tidak memakai mock default.
- [ ] Hilangkan business logic berbasis username `Arka`.
- [ ] Gunakan user ID/session data.

### Error handling

- [ ] API timeout.
- [ ] No internet.
- [ ] Unauthorized.
- [ ] Server error.
- [ ] Invalid response.
- [ ] Asset loading error.
- [ ] Permission denied.

### Web

- [ ] `flutter analyze` clean.
- [ ] `flutter test` green.
- [ ] `flutter build web --release` green.
- [ ] Test Chrome.
- [ ] Test Safari.
- [ ] Test Edge.
- [ ] Test mobile viewport.
- [ ] Test direct route refresh.
- [ ] Test deploy subpath.

Current known blocker:

```text
flutter_tts-4.2.5
invalid_runtime_check_with_js_interop_types
```

Jangan menyatakan web release siap sebelum build release sukses.

---

## 7. Test Plan

### 7.1 Test yang sudah ada

Coverage saat ini mencakup beberapa test:

- Auth.
- Home.
- History.
- Jelajah.
- Hitung Hewan.
- Leaderboard.
- Main navigation.
- Missions.
- Onboarding.
- Profile.
- Splash.
- Sketch Challenge.
- Remote repositories.

### 7.2 Test yang wajib ditambahkan

```text
test/features/home/home_responsive_test.dart
test/features/home/home_banner_test.dart
test/features/badges/badge_collection_screen_test.dart
test/features/sketch_to_story/sketch_to_story_flow_test.dart
test/features/audio/audio_prompt_test.dart
test/core/responsive/responsive_layout_test.dart
test/core/assets/asset_paths_test.dart
test/app/app_router_test.dart
```

### 7.3 Overflow helper

Setiap responsive widget test minimal memeriksa:

```dart
expect(tester.takeException(), isNull);
```

Set ukuran view sebelum `pumpWidget` dan reset setelah test.

### 7.4 Acceptance global

- Tidak ada overflow.
- Tidak ada exception saat screen dibuka.
- CTA utama dapat ditekan.
- Back navigation benar.
- Loading tidak blank.
- Error dapat retry.
- Asset utama tampil.
- Teks tidak terpotong.
- Bottom navigation tidak menutup konten.

---

## 8. Asset Roadmap

### Existing asset groups

```text
assets/avatar/
assets/background/
assets/backsound/
assets/badge/
assets/font/
assets/gif/
assets/hitung_hewan/
assets/images/
assets/karakter/
assets/logo/
assets/sketch challenge/hewan/
```

### Asset baru yang direncanakan

```text
assets/images/home_adventure_01.png
assets/images/home_adventure_02.png
assets/images/home_adventure_03.png
```

Optional audio jika TTS tidak dipakai:

```text
assets/audio/home_greeting.mp3
assets/audio/home_adventure.mp3
assets/audio/sketch_instruction.mp3
assets/audio/story_intro.mp3
assets/audio/reward_badge.mp3
```

### Asset quality rules

- Sumber banner minimal `1116 × 348`.
- Untuk high-density minimal `2220 × 692`.
- Gunakan safe zone.
- Teks dinamis dirender Flutter.
- Kompres asset besar.
- Lazy-load asset non-kritis.
- Jangan preload semua avatar/GIF/audio.
- Semua asset baru masuk `AssetPaths`.

---

## 9. Definition of Done Per Task

Agent hanya boleh menandai task selesai jika:

1. Implementasi sesuai folder feature.
2. Tidak merusak logic existing.
3. Portrait aman.
4. Landscape aman.
5. Tablet/smartboard aman bila relevan.
6. Loading/empty/error state tersedia bila task memakai data.
7. Asset fallback tersedia bila relevan.
8. Route dan CTA sudah diuji.
9. Test terkait ditambah atau diperbarui.
10. `flutter analyze` bersih.
11. Test terkait pass.
12. Tidak ada file preview/temp tertinggal.
13. Tidak ada claim validation yang belum dijalankan.

---

## 10. Urutan Kerja Agent

Saat menerima task baru, agent mengikuti urutan ini:

```text
1. Baca PRD ini.
2. Cari file existing yang relevan.
3. Baca test terkait.
4. Cek git status dan jangan menimpa perubahan user.
5. Pilih solusi paling kecil.
6. Implementasikan tanpa membuat abstraction berlebihan.
7. Tambahkan test kecil untuk logic non-trivial.
8. Jalankan analyze.
9. Jalankan test terkait.
10. Jalankan full test bila perubahan lintas fitur.
11. Laporkan file yang berubah.
12. Laporkan command dan hasil validasi secara jujur.
```

Jika requirement ambigu:

- Pilih perilaku yang paling konsisten dengan UI existing.
- Jangan mengubah logic backend tanpa konfirmasi.
- Jangan mengganti asset locked.
- Jangan membuat fitur tambahan di luar task.

---

## 11. Prioritas Global

### P0 — Stabilitas pengalaman

```text
Responsive layout
Home dynamic banner
Audio prompt
Usability validation
Overflow tests
CTA/navigation correctness
```

### P1 — Kesiapan produk

```text
Sketch-to-Story backend
Session persistence
Onboarding persistence
Remote badges
Remote leaderboard
Profile photo upload
Mission detail
Release web build
```

### P2 — Pengembangan lanjutan

```text
Teacher dashboard
Parent dashboard
Offline mode
Story sharing
Analytics
Localization
More games
Personalization
```

---

## 12. Current First Sprint

Agent harus mengerjakan dalam urutan berikut:

### Sprint 1

1. Audit `HomeScreen` responsive.
2. Buat layout selector.
3. Buat `HomeBanner` model/repository/widget.
4. Ganti `HomeAdventureCard` secara aman.
5. Tambahkan loading/error/empty state.
6. Tambahkan widget tests banner.
7. Tambahkan viewport tests portrait dan landscape.
8. Jalankan analyze dan test.

### Sprint 2

1. Buat `AudioPromptButton`.
2. Integrasikan ke Home banner.
3. Integrasikan ke Sketch-to-Story hero.
4. Tambahkan TTS error handling.
5. Tambahkan test state audio.

### Sprint 3

1. Audit Sketch Challenge landscape.
2. Audit Sketch-to-Story landscape.
3. Audit bottom nav.
4. Audit tablet/smartboard.
5. Tambahkan test overflow.

### Sprint 4

1. Pisahkan mock dan production dependency.
2. Hapus debug route production.
3. Perbaiki session/onboarding persistence.
4. Cek build release web.

---

## 13. Definition of Product Ready

Sketchoo dianggap siap beta jika:

- Semua core screen terbuka tanpa crash.
- Home responsive pada portrait dan landscape.
- Dynamic banner bekerja.
- Sketch Challenge dapat diselesaikan.
- Sketch-to-Story memiliki state flow jelas.
- Badge dan progress tidak memakai hardcoded username.
- Session dapat dipulihkan.
- Error/retry state tersedia.
- Tidak ada debug route production.
- Test responsive pass.
- `flutter analyze` pass.
- `flutter test` pass.
- `flutter build web --release` pass jika web termasuk target beta.

Sketchoo dianggap siap production jika tambahan berikut selesai:

- Backend semua core flow.
- Teacher area atau route dihapus dari scope.
- Upload profile aktif.
- Story persistence aktif.
- Monitoring error.
- Asset optimization.
- Device testing nyata.
- Privacy dan parental control.
