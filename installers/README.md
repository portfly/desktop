# Installerlar va release

Windows, macOS va Linux. Har platforma — bitta buyruq; natija `dist/` papkasiga chiqadi.

| Platforma | Buyruq | Natija (`dist/`) |
|---|---|---|
| Windows | `pwsh ./scripts/build_windows.ps1` | `portfly-setup-<versiya>.exe`, `Portfly-<versiya>-windows-portable.zip` |
| macOS | `./scripts/build_macos.sh` | `Portfly-<versiya>.dmg`, `Portfly-<versiya>-macos.zip` |
| Linux | `./scripts/build_linux.sh` | `portfly_<versiya>-<build>_amd64.deb`, `Portfly-<versiya>-x86_64.AppImage` |

**Versiya** faqat `pubspec.yaml` dagi `version: 1.2.3+45` dan olinadi (`1.2.3` — versiya, `45` — build raqami).
Skriptlarga versiya berilmaydi — yangi chiqarishda faqat `pubspec.yaml` o'zgartiriladi.

**Ikonka** — yagona manba `assets/icon/icon.png` (kvadrat, ≥ 1024 px). Build skriptlari undan ikonkalarni qayta yaratadi (`tool/gen_app_icons.py` + `flutter_launcher_icons`). Faqat ikonkalarni yangilash:
`./scripts/generate_icons.sh`. Talab: Python 3 + Pillow (`pip install pillow`).

## Tuzilma

```
installers/
  windows/portfly_app.iss        Inno Setup skripti (AppId doimiy)
  linux/me.portfly.app.desktop  menyu yorlig'i (.deb va AppImage)
  linux/deb/                            control shabloni, postinst/postrm
  linux/appimage/AppRun                 AppImage kirish nuqtasi
scripts/
  build_windows.ps1  build_macos.sh  build_linux.sh  generate_icons.sh
  publish_release.sh                    GitHub Release: sarlavha, CHANGELOG.md matni, fayl nomlari
  lib/common.sh                         versiya, dart-define, umumiy funksiyalar (macOS/Linux)
.github/workflows/release.yml           tag -> Windows, macOS, Linux -> GitHub Release
```

## Ilova sozlamalari (env)

Har uch skript quyidagilarni `--dart-define` orqali ilovaga uzatadi (berilmasa — standart qiymat):

| O'zgaruvchi | Ma'nosi | Standart |
|---|---|---|
| `API_URL` | Backend | `https://api.portfly.me` |
| `APPCAST_URL` | Avtomatik yangilanish manbasi (`appcast.xml`) | bo'sh — yangilanish o'chiq |

Boshqalar: `SKIP_ICONS=1` (ikonkalarni qayta yaratmaslik), Linux'da `SKIP_APPIMAGE=1`, `DEB_MAINTAINER="Ism <email>"`.

## Windows

Talab: Flutter, Visual Studio (C++ desktop), [Inno Setup 6](https://jrsoftware.org/isdl.php), Python + Pillow.

- Start menyu va ish stoli yorlig'i (ish stoli — o'rnatishda belgilanadigan katakcha, odatiy yoqilgan), uninstaller
  ("Ilovalar va xususiyatlar"), ilova ikonkasi.
- Odatiy o'rnatish — joriy foydalanuvchi uchun (administrator kerak emas); o'rnatuvchida "barcha foydalanuvchilar" ni tanlash mumkin.
- **Portable**: zip ochiladi va `Portfly\portfly_app.exe` ishga tushiriladi, o'rnatish kerak emas. Ma'lumotlar baribir
  `%APPDATA%` da turadi.
- **Yangilash**: `AppId` o'zgarmaydi — yangi installer avvalgi versiyani topadi, ishlab turgan ilovani yopadi va
  o'sha papkaga almashtiradi (eski `data\` tozalanadi). Foydalanuvchi ma'lumotlari (`%APPDATA%`) saqlanadi.
- Imzolash (ixtiyoriy): `WINDOWS_CERT_PFX_BASE64`, `WINDOWS_CERT_PASSWORD` — exe va installer `signtool` bilan imzolanadi.

## macOS

Talab: Xcode, CocoaPods, `brew install create-dmg`, Python + Pillow.

DMG oynasi: ilova ikonkasi va `Applications` papkasiga havola — sudrab tashlab o'rnatiladi.

Imzolash va notarizatsiya (berilmasa — imzosiz build, Gatekeeper ogohlantiradi):

| O'zgaruvchi | |
|---|---|
| `MACOS_SIGN_IDENTITY` | `Developer ID Application: <Nomi> (<TEAMID>)` |
| `MACOS_CERTIFICATE_P12_BASE64`, `MACOS_CERTIFICATE_PASSWORD` | CI uchun: sertifikat vaqtinchalik keychain'ga import qilinadi (lokalda — o'z keychain'ingizdagi sertifikat yetarli) |
| `APPLE_ID`, `APPLE_TEAM_ID`, `APPLE_APP_PASSWORD` | Notarizatsiya (app-specific password) |
| `NOTARY_KEYCHAIN_PROFILE` | Yoki: `xcrun notarytool store-credentials` profili |

`.p12` ni base64 qilish: `base64 -i cert.p12 | pbcopy`.

## Linux

Talab: Flutter, `clang cmake ninja-build pkg-config libgtk-3-dev`
, `dpkg-deb`, Python + Pillow. `appimagetool`
birinchi ishga tushirishda `build/tools/` ga yuklab olinadi (yoki `APPIMAGETOOL=<yo'l>`).

- `.deb`: ilova `/opt/portfly_app`, buyruq `/usr/bin/portfly_app` (symlink), menyu yorlig'i
  `/usr/share/applications/me.portfly.app.desktop`, ikonkalar `/usr/share/icons/hicolor/*/apps/`.
  O'rnatish: `sudo apt install ./dist/portfly_*.deb`.
- AppImage: o'rnatishsiz ishga tushadi — `chmod +x Portfly-*.AppImage && ./Portfly-*.AppImage`.
  GStreamer AppImage ichida yo'q — tizimda bo'lishi kerak (Ubuntu/Fedora desktop'da odatda o'rnatilgan).

## Chiqarish (GitHub Release)

Release `v*` tag bilan chiqadi: tag push qilinadi, qolganini GitHub Actions bajaradi. Release qo'lda yaratilmaydi.

### 1. Tayyorlash

```sh
git switch main && git pull
flutter analyze && flutter test
```

`git status` toza bo'lishi kerak — tag faqat commit qilingan kodni yig'adi.

### 2. Versiyani oshirish

`pubspec.yaml`:

```yaml
version: 1.1.0+2
```

- `1.1.0` — foydalanuvchi ko'radigan versiya (tuzatish — `1.1.1`, yangi imkoniyat — `1.2.0`).
- `+2` — build raqami. **Har release'da oshadi**: `.deb` paketi va avtomatik yangilanish shu raqamga qaraydi.

`CHANGELOG.md` ga shu versiya bo'limi qo'shiladi — Release matni shundan olinadi (inglizcha, qisqa, foydalanuvchi tilida):

```md
## 1.1.0

- Attach images to tasks.
- Crash fixes and other bug fixes.
```

### 3. Commit va tag

```sh
git commit -am "Release 1.1.0"
git tag v1.1.0
git push origin main v1.1.0
```

Tag pubspec versiyasiga mos bo'lishi shart: `v1.1.0` yoki `v1.1.0+2`. Mos kelmasa yoki `CHANGELOG.md` da shu versiya
bo'lmasa — workflow birinchi qadamda to'xtaydi.

**Sinov versiyasi (pre-release):** tagda `-` bo'lsa Release *Pre-release* belgisi bilan chiqadi va "Latest" bo'lmaydi.
Pubspec ham shunday: `version: 1.2.0-beta.1+3` → `git tag v1.2.0-beta.1`.

### 4. CI nima qiladi

`release.yml` uch tizimda installerlarni yig'adi va **GitHub Release yaratadi** (`scripts/publish_release.sh`): sarlavha
`v 1.1.0`, matni `CHANGELOG.md` dan. Bitta tizim yiqilsa, Release tayyor fayllar bilan chiqadi; qolgani *Re-run failed
jobs* bilan qo'shiladi. Fayllar sahifada shunday ko'rinadi (sha256 ni GitHub o'zi ko'rsatadi):

| Sahifadagi nomi | Fayl |
|---|---|
| Windows 64 bit: Installer | `portfly-setup-<versiya>.exe` |
| Windows 64 bit: Portable | `Portfly-<versiya>-windows-portable.zip` |
| macOS 12+: Installer | `Portfly-<versiya>.dmg` |
| macOS 12+: App (zip) | `Portfly-<versiya>-macos.zip` |
| Linux 64 bit: Debian, Ubuntu (deb) | `portfly_<versiya>-<build>_amd64.deb` |
| Linux 64 bit: AppImage | `Portfly-<versiya>-x86_64.AppImage` |

Secret'larsiz ham Release chiqadi: installerlar imzosiz bo'ladi (Windows SmartScreen va macOS Gatekeeper ogohlantiradi).

### 5. Kuzatish va tekshirish

- **Actions** sahifasida *Release* workflow yashil bo'lishi kerak.
- **Releases** sahifasida `v 1.1.0`: yuqoridagi oltita fayl.
- Kamida bitta platformada o'rnatib, kirib ko'ring.

### 6. Muammo bo'lsa

**Build yiqildi, kod tuzatildi** — tag o'chirilib, tuzatilgan commit'ga qayta qo'yiladi:

```sh
git push origin :refs/tags/v1.1.0 && git tag -d v1.1.0
# tuzatish, commit, push
git tag v1.1.0 && git push origin v1.1.0
```

Release yaratilib ulgurgan bo'lsa, avval uni GitHub'da o'chiring (Releases → Delete).

**Bitta workflow'ni qayta ishga tushirish** — Actions → workflow → *Re-run failed jobs*.

**Tag'siz sinov build** — Actions → workflow → *Run workflow* (`workflow_dispatch`). Installerlar artifact sifatida
qoladi; Release yaratilmaydi.

### 7. Release'dan keyin

Avtomatik yangilanish ishlatilsa — `appcast.xml` yangilanadi ([Avtomatik yangilanish](#avtomatik-yangilanish)).

## CI sozlamalari (Secrets va Variables)

Repo **Settings → Secrets and variables → Actions**. Hammasi ixtiyoriy: berilmasa tegishli qadam o'tkazib yuboriladi
(imzosiz build).

**Variables**

| Nomi | Ma'nosi |
|---|---|
| `API_URL` | Backend (standart — prod) |
| `APPCAST_URL` | Desktop avtomatik yangilanish manbasi |
| `SPARKLE_PUBLIC_ED_KEY` | macOS Sparkle public key |
| `MACOS_SIGN_IDENTITY` | `Developer ID Application: ... (TEAMID)` |
| `DEB_MAINTAINER` | `.deb` maintainer (`Ism <email>`) |

**Secrets**

| Nomi | Ma'nosi |
|---|---|
| `MACOS_CERTIFICATE_P12_BASE64`, `MACOS_CERTIFICATE_PASSWORD` | Developer ID sertifikati (.p12) |
| `APPLE_ID`, `APPLE_TEAM_ID`, `APPLE_APP_PASSWORD` | macOS notarizatsiya |
| `WINDOWS_CERT_PFX_BASE64`, `WINDOWS_CERT_PASSWORD` | Windows kod imzosi (.pfx) |

## Avtomatik yangilanish

`auto_updater` — faqat **Windows** (WinSparkle) va **macOS** (Sparkle). Linux'da yangilanish — yangi `.deb`/AppImage.
Ilova `APPCAST_URL` berilgandagina fonda (6 soatda bir) tekshiradi (`lib/core/platform/app_updater.dart`).

**Bir martalik sozlash (imzo kalitlari):**

```sh
dart run auto_updater:generate_keys     # macOS va Windows'da alohida
```

- macOS: chiqqan `SUPublicEDKey` qiymati -> `SPARKLE_PUBLIC_ED_KEY` (build skripti uni ilova `Info.plist` iga yozadi).
  Private key macOS keychain'da qoladi.
- Windows: `dsa_pub.pem` -> `windows/runner/resources/dsa_pub.pem` (commit qilinadi; fayl bo'lsa build uni avtomatik
  resurs sifatida ulaydi). `dsa_priv.pem` — **maxfiy**, repo'ga qo'shilmaydi.

**Har release'da:**

1. Fayllarni imzolash:
   ```sh
   dart run auto_updater:sign_update dist/Portfly-1.1.0-macos.zip          # sparkle:edSignature
   dart run auto_updater:sign_update dist/portfly-setup-1.1.0.exe         # sparkle:dsaSignature
   ```
2. `appcast.xml` ga yangi `<item>` qo'shish (macOS va Windows uchun `sparkle:os` bilan) va uni `APPCAST_URL`
   manziliga joylash (masalan, Release fayli yoki sayt):
   ```xml
   <item>
     <title>1.1.0</title>
     <sparkle:version>2</sparkle:version>
     <sparkle:shortVersionString>1.1.0</sparkle:shortVersionString>
     <enclosure url="https://github.com/portfly/desktop/releases/download/v1.1.0/Portfly-1.1.0-macos.zip"
                sparkle:os="macos" sparkle:edSignature="..." length="..." type="application/octet-stream"/>
   </item>
   <item>
     <title>1.1.0</title>
     <enclosure url="https://github.com/portfly/desktop/releases/download/v1.1.0/portfly-setup-1.1.0.exe"
                sparkle:os="windows" sparkle:version="1.1.0+2" sparkle:installerArguments="/SILENT /SP- /NOICONS"
                sparkle:dsaSignature="..." length="..." type="application/octet-stream"/>
   </item>
   ```
   `/SILENT` — Windows yangilanishi ko'rinmas o'rnatiladi va ilova o'zi qayta ochiladi.
