# Portfly Desktop

Portfly'ning Windows, macOS va Linux ilovasi (Flutter). Mobil ilova (Android, iOS) alohida — `portfly_app` reposida.
Dizayn tokenlari va ikonkalar `portfly_web` dan. Backend — `portfly` (Django REST), sayt ishlatadigan API.

`lib/features`, `lib/core` va `lib/l10n` mobil ilova bilan umumiy asosga ega: umumiy imkoniyat o'zgarsa, ikkala repoda
ham o'zgartiriladi. Faqat desktopga xos kod — `lib/core/platform` (oyna, avtomatik yangilanish) va
`lib/app/shell/window_caption.dart` (oyna sarlavhasi).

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

## Qoidalar

- **Auth.** `X-Portfly-Client: app` — tokenlar javob tanasida, keyin `Authorization: Bearer`. Cookie ishlatilmaydi.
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
