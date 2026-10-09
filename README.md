# Kuryer (menu_courier_app)

Tushlik yetkazib berish tizimining **kuryer ilovasi**. Oshxona buyurtmani "Tayyor" qiladi →
kuryer olib ketadi → mijozga yetkazadi → mijozning QR kodini skanerlaydi → yetkazilganini
va to'lov olinganini tasdiqlaydi.

> Backend hali yo'q — barcha ma'lumot **mock datasource**dan keladi (repository interfeysi
> ortida). Backend tayyor bo'lganda `core/di/injection.dart` dagi ikkita mock qatori
> remote datasource bilan almashadi.

Hujjatlar (kontrakt, BR-1..BR-17, vazifalar): [`../Projects-FinTech/01_Projects/menu_app/`](../Projects-FinTech/01_Projects/menu_app/)

## Ishga tushirish

```bash
flutter pub get
flutter run            # simulyator / qurilma
flutter analyze        # 0 issue bo'lishi kerak
flutter test           # unit + widget testlar
```

## Mock akkauntlar

| Login | Parol | Natija |
|-------|-------|--------|
| `courier` | `courier123` | Kiradi (Akmal Karimov) |
| `kitchen` | `kitchen123` | Rad etiladi — "Bu ilova faqat kuryerlar uchun." |

## QR tokenlar (qo'lda sinash uchun)

Simulyatorda kamera yo'q — **debug** build'da skaner ekranining pastida "QR token (debug)"
maydoni bor, token shu yerga yoziladi.

| Buyurtma | Holat | To'lov | `qr_token` |
|----------|-------|--------|------------|
| 8450926 | Yo'lda | 💵 Naqd 42 000 | `d549bd0b0401bb26d841ae01ddf7ec45` |
| 2786413 | Yo'lda | 💳 Karta 83 000 | `eaa55fd3bc5dc2290066de04e0b05e81` |
| 5903148 | Yo'lda | 📦 To'langan | `0c7884fecb6ee0208ea49c5a27c3a062` |
| 4821937 | Tayyor | 💵 Naqd 77 000 | `98845e9c7d819c49fc48e07f4a039c85` — avval "Olib ketdim" |
| 9025671 | Topshirilgan | — | `b2412b95246977747f87abb03eb160d2` — 409 xabari |

Hammasi: `lib/features/orders/data/datasources/mock_orders_seed.dart`. Mock holati xotirada —
ilova qayta ishga tushsa boshlang'ich holatga qaytadi.

## Ekranlar

- **Login** — admin bergan login/parol; faqat `courier` roli kiradi.
- **Buyurtmalar** — "Tayyor" / "Yo'lda" tablari; tayyorlarni belgilab **"Olib ketdim (n)"** (bulk).
- **Buyurtma tafsiloti** — xarita (OSM), manzil izohi, to'lov, tarkib; **"Yo'nalish"** (Yandex / Google).
- **QR skanerlash** — kamera (chiroq tugmasi bilan) → katta raqam + to'lov ko'rsatmasi →
  **"Topshirildi"** (tasdiq oynasi bilan).

## Tuzilma

```
lib/
├── app/            # app.dart, router (auth redirect), theme
├── core/           # di (get_it), error (Failure), utils (guard, money), services, widgets
└── features/
    ├── auth/       # login, AuthCubit (global sessiya)
    └── orders/     # ro'yxat, pickup, tafsilot, QR skan, topshirish
        ├── data/         # datasources (interfeys + mock), models (JSON), repositories
        ├── domain/       # entities, repository interfeyslari
        └── presentation/ # cubit, pages, widgets
```

Stack: `flutter_bloc` (Cubit) · `go_router` · `get_it` · `fpdart` (`Either<Failure, T>`) ·
`flutter_map` · `mobile_scanner` · `url_launcher`.
