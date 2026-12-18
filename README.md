# Portfly Desktop

Portfly'ning Windows, macOS va Linux ilovasi (Flutter). Mobil ilova (Android, iOS) alohida — `portfly_app` reposida.
Dizayn tokenlari va ikonkalar `portfly_web` dan. Backend — `portfly` (Django REST), sayt ishlatadigan API.

`lib/features`, `lib/core` va `lib/l10n` mobil ilova bilan umumiy asosga ega: umumiy imkoniyat o'zgarsa, ikkala repoda
ham o'zgartiriladi. Faqat desktopga xos kod — `lib/core/platform`, `lib/app/desktop_integration.dart`,
`lib/app/shell/{window_caption,update_banner}.dart`, `lib/features/notifications/application/desktop_alerts.dart` va
`lib/features/settings/presentation/desktop_section.dart`.

## Ishga tushirish

```sh
flutter run                                                    # prod API: https://api.portfly.me
flutter run -d linux --dart-define=API_URL=http://localhost:8000
```

## Tuzilma

```
lib/
  app/                 MaterialApp, marshrutlar, sozlamalar (mavzu/til), xizmatlar
    shell/             AppShell (tab / panel), AppScaffold, TopBarTools, oyna sarlavhasi
  core/                feature'larga bog'liq bo'lmagan qatlam
    network/           ApiClient, ApiException, xato matni
    theme/ layout/ icons/ format/ storage/ platform/ config/
    widgets/           UI kit: AppButton, AppTextField, AppModal, selection, AsyncView, runAction...
  features/<nom>/      data/ (API va modellar), presentation/ (ekranlar), kerak bo'lsa application/
  l10n/
    en/<feature>.json  inglizcha manba: har bir feature o'z fayli
    arb/               tarjimalar va generatsiya qilingan app_en.arb
    gen/               flutter gen-l10n natijasi
```

## Kompyuter bilan bog'lanish

- **Soat yonidagi belgi** (`system_tray.dart`, `linux_tray.dart`). X oynani yashiradi, ilova belgida qoladi; menyudagi
  "Chiqish" to'liq yopadi. Belgi uchun joyi yo'q Linux ish stollarida X ilovani yopadi. Windows va macOS'da
  `packages/tray_manager`, Linux'da to'g'ridan-to'g'ri D-Bus. Rasmlar: `python3 tool/gen_tray_icons.py` -> `assets/tray`.
- **Xabarnomalar** (`system_notifier.dart`, `desktop_alerts.dart`). Windows va macOS'da burchakda chiqadigan o'z oynachamiz:
  rasmini `popup_painter.dart` chizadi, oynani `windows/runner/toast_popup.cpp` va `macos/Runner/ToastPopup.swift` ko'rsatadi, ruxsat
  so'ralmaydi. Linux'da tizimniki (D-Bus), chunki Wayland oynani burchakka qo'ydirmaydi. Bildirishnomalar va chat xabarlari, oyna oldinda bo'lsa ham; faqat ko'z oldida ochiq chat jim turadi. Chat belgilashi (@) ikki marta chiqmaydi, bitta port xabarlari bitta xabarnomada almashadi.
- **Timer panelchasi** (`timer_panel.dart`, `timer_panel_app.dart`). O'z timerim yursa hamma oynalar ustida kichik soat
  chiqadi; ostida ochiq vazifalarim, ▶ bilan timer o'sha vazifaga o'tadi. Panelcha alohida Flutter dvigatelida ishlaydi
  (`--mini-panel`), ishni asosiy ilova qiladi, xabarlar `portfly/mini` kanalida. Oyna: `windows/runner/mini_panel.cpp`,
  `linux/runner/mini_panel.cc`, `macos/Runner/MiniPanel.swift`. Fon shisha: Windows'da DWM blur, macOS'da
  NSVisualEffectView, Linux'da faqat yarim shaffof. Linux'da panelcha alohida jarayon (`portfly --mini-panel`, X11
  orqali, 3-fd'dagi socket'da JSON qatorlar): Wayland oynaga "doim ustida" turishga ruxsat bermaydi, XWayland beradi.
- **Yangi versiya** (`update_checker.dart`). Ochilganda va har 6 soatda `https://portfly.me/releases/desktop.json`;
  yangisi bo'lsa tepada xabar chiqadi, tugma shu kompyuterga mos faylni yuklab oladi.
- **Kompyuter yonganda ochilish** (`autostart.dart`). Windows va Linux'da `--hidden` bilan: oyna ko'rinmaydi.
- **Terminal buyrug'i** (`cli/`). Alohida konsol dasturi (`dart compile exe`), ilova bilan birga o'rnatiladi:
  `portfly help`, `portfly tasks`, `portfly start UXC`, `portfly send <port> "..."`, `portfly upgrade`, `--json`. Buyruqsiz yoki
  `--hidden` bilan ilovani ochadi. Ilova saqlagan sessiyani OS omboridan o'qiydi, tokenni faqat xotirada yangilaydi.
- **Bitta nusxa.** Ilova qayta ochilsa, ishlab turgan oyna oldinga chiqadi (debug buildda o'chiq).

## Qoidalar

- **Auth.** `X-Portfly-Client: app` — tokenlar javob tanasida, keyin `Authorization: Bearer`. Cookie ishlatilmaydi.
- **Sessiya ombori** (`packages/portfly_vault`, ilova va CLI uchun bitta). Windows — DPAPI bilan shifrlangan
  `%APPDATA%\Portfly\session.dat`, macOS — Keychain (CLI birinchi o'qishda ruxsat so'raydi), Linux — Secret Service
  (GNOME Keyring, KWallet), u bo'lmasa `0600` fayl. Kirgandan keyin sessiya qurilma kalitiga bog'lanadi (`POST /auth/device/`),
  har bir so'rov `X-Portfly-Proof` bilan imzolanadi: tokenni kalitsiz ishlatib bo'lmaydi. 1.0.16 gacha sessiya shifrlanmagan
  sozlamalarda edi — birinchi ochilishda omborga ko'chiriladi.
- **Til.** 10 til. Birinchi ochilishda qurilma tili (qo'llansa), aks holda inglizcha; kirgach `User.language`.
  Har bir so'rovda `Accept-Language`. Server xabarlari foydalanuvchi tilida keladi va qayta tarjima qilinmaydi: kodda matn
  solishtirilmaydi, faqat `code` maydoni (`ApiException.code`).
- **Matnlar.** Ekranda qattiq yozilgan matn yo'q: `context.l10n`. Yangi matn: `lib/l10n/en/<feature>.json`, keyin
  `python3 tool/gen_l10n.py && flutter gen-l10n`. Sonli matn — ICU plural: `{count, plural, =1{1 task} other{{count} tasks}}`.
- **RTL (arabcha).** `EdgeInsetsDirectional`, `AlignmentDirectional`, `TextAlign.start/end`, `BorderDirectional`.
  Yo'nalishli ikonka `tool/gen_icons.py` dagi `DIRECTIONAL` da.
- **Sana.** `context.formatDate / formatDateTime / timeAgo` (`core/format/dates.dart`) — tilga mos. Pul serverdan satr
  sifatida keladi, double bilan hisoblanmaydi.
- **O'lchamlar.** Tugma va bosiladigan joy kamida 44px, input matni 16px — barcha qurilmalarda. Sichqonchaga xos narsa faqat qo'shimcha.
- **Boshqaruv elementlari.** Faqat `core/widgets`: `AppTextField`, `SegmentedControl`, `ChipGroup`, `SelectTile`, `AppSwitch`, `showAppModal`.
- **Yozish amallari.** `runAction(context, () => ...)`: xato toast bilan, `phone_required` — xavfsizlik sahifasiga taklif.
- **Portfly qoidalari.** Port ishlari telefon tasdiqlashni talab qiladi. Yopilgan port faqat o'qiladi. Shaxsiy xabar yo'q,
  faqat port chati. Telefon va Telegram hech qachon boshqa odamga ko'rsatilmaydi.
- **Kod izohlari yozilmaydi.** Hujjat satri faqat o'zbekcha va faqat zarur joyda.

## Generatsiya

```sh
python3 tool/gen_icons.py                 # portfly_web ikonkalari -> assets/icons + AppIcons
python3 tool/gen_l10n.py && flutter gen-l10n
python3 tool/gen_tray_icons.py            # soat yonidagi belgi
./scripts/generate_icons.sh               # ilova ikonkasi: assets/icon/icon.png
```

## Tekshirish

```sh
flutter analyze
flutter test
```

`test_e2e/` — ilovaning API qatlami haqiqiy backend bilan (ikki foydalanuvchi oqimi). Odatiy `API_URL` da o'tkazib yuboriladi.
Dev bazaga tegmaslik uchun `manage.py testserver` da ishga tushiriladi, sozlash fayl boshida:

```sh
flutter test --no-pub test_e2e --dart-define=API_URL=http://<konteyner-ip>:8099
```

## Installerlar va release

Windows (.exe), macOS (.dmg), Linux (.deb, AppImage) — [installers/README.md](installers/README.md#chiqarish-github-release).
