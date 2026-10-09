# Oshxona (menu_kitchen_app)

Tushlik yetkazib berish tizimining **oshxona ilovasi**. Oshxona xodimi
planshet/TV'da bugun har bir setdan nechta pishirish kerakligini ko'radi va
tayyor buyurtmalarni **"Tayyor"** deb belgilaydi (mijozga xabar ketadi).

- Buyurtma qabuli 13:00 gacha (server vaqti, Asia/Tashkent), yetkazish 14:00 gacha.
- Backend hali yo'q — barcha ma'lumot **mock datasource** dan keladi
  (`features/*/data/datasources/*_mock_data_source.dart`). Remote datasource
  shu interfeyslarni (`AuthDataSource`, `KitchenDataSource`) amalga oshirsa —
  repository va UI o'zgarmaydi.

## Ishga tushirish

```bash
flutter pub get
flutter run                     # oddiy rejim
flutter analyze
flutter test
dart format .
```

Demo uchun mock sozlamalari:

```bash
# Mock server soati 12:58 dan boshlanadi → 2 daqiqadan keyin "Qabul yopildi"
flutter run --dart-define=MOCK_SERVER_TIME=12:58

# Real-time oqim vaqti-vaqti bilan uziladi → "Qayta ulanmoqda" + polling
flutter run --dart-define=MOCK_FLAKY=true
```

## Mock akkauntlar

| Login | Parol | Natija |
|-------|-------|--------|
| `kitchen` | `kitchen123` | Kiradi (rol `kitchen`) |
| `courier` | `courier123` | Kirmaydi — "Bu ilova faqat oshxona xodimlari uchun" |

## Ekranlar

- **Login** — admin bergan login + parol; faqat `kitchen` roli kiradi.
- **Oshxona** — monitoring (Set 1 / Set 2 porsiyalari, jami, 🍱 bir kunlik /
  📦 paket), "Qabul yopildi — yakuniy son" banneri (`is_closed` serverdan),
  buyurtmalar ro'yxati (Qabul qilindi / Tayyor), bitta yoki ko'p tanlab
  "Tayyor", katta ekran rejimi, real-time ulanish indikatori.
  Keng ekranda (≥ 840 px) monitoring va ro'yxat yonma-yon. Ekran ochiq
  turganda qurilma uxlamaydi (wakelock).

## Struktura

```
lib/
├── app/            # app.dart, router (go_router), theme
├── core/           # di (get_it), error (Failure, ServerException),
│                   # services (wakelock), utils (guard, typedefs), widgets
└── features/
    ├── auth/       # login, AuthCubit (global sessiya)
    └── kitchen/    # summary, buyurtmalar, real-time oqim, "Tayyor"
        ├── data/         # datasources (mock), models (fromJson/toJson), repositories
        ├── domain/       # entities, repository interfeysi
        └── presentation/ # cubit, pages, widgets
test/
├── unit/           # cubit, repository, model testlari
└── widget/         # login oqimi, oshxona sahifasi
```

Stack: flutter_bloc (Cubit) · equatable · go_router · get_it · fpdart
(`Either<Failure, T>`) · wakelock_plus.

## Hujjatlar

Kontrakt, biznes qoidalari (BR-1..BR-17) va vazifalar — docs vault:
`../Projects-FinTech/01_Projects/menu_app/`
(asosiysi: `02 - API/01 - Tizim kontrakti (Draft v0).md`).
