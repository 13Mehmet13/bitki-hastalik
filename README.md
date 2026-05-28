# Yeşil Asistan — Bitki Bakım Defteri

> **Bitkinin fotoğrafını çek, türünü tanı, sulama ve bakım takvimini al, hastalık varsa erken yakala.**

![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-blue)
![Flutter](https://img.shields.io/badge/Flutter-3.24%2B-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.5%2B-0175C2?logo=dart)
![Zorluk](https://img.shields.io/badge/Zorluk-%E2%AD%90%E2%AD%90%E2%AD%90-yellow)
![Puan](https://img.shields.io/badge/Puan-Tavan%2035p-blue)
![Hafta](https://img.shields.io/badge/Hafta-13-gray)
![Lisans](https://img.shields.io/badge/License-MIT-green)
![Durum](https://img.shields.io/badge/Durum-Launched-brightgreen)

<!-- Kodunuzu yazdiktan sonra asagidaki bolumleri doldurun ve ekleyin:
![CI](https://github.com/KULLANICI_ADI/yesil-asistan/actions/workflows/flutter.yml/badge.svg)
![Codecov](https://codecov.io/gh/KULLANICI_ADI/yesil-asistan/branch/main/graph/badge.svg)
-->

## Özet

**Yeşil Asistan**, evinde bitki büyüten ev hanımları, balkon bahçıvanları, kafelerde yeşil köşe sahibi işletmeler ve okul biyoloji öğrencileri için tasarlanmış bir Flutter mobil uygulamasıdır. Bitki fotoğrafı çekersiniz; uygulama PlantNet API'si ile **5 saniye** içinde türü tanır (örn. *Monstera deliciosa*, *Sansevieria trifasciata*, *Pelargonium*); doğru sulama, ışık ve gübre takvimini otomatik kurar; hatırlatmalar yerel bildirimle gelir. Yaprak sararma, lekelenme veya kuruma görüldüğünde **hastalık tespiti** modülü ile fotoğraftan tanı önerir.

Hava durumu (Open-Meteo, anahtarsız) entegrasyonu ile **akıllı sulama**: yağmur tahmin edildiğinde "bugün sulama atla" bildirimi; sıcak hava dalgalarında "bir kez ekstra sula" uyarısı. Bitkilerin **büyüme zaman tüneli** fotoğraflar ile tutulur, kullanıcı 6 ay sonra "ne kadar büyüdü" diye paylaşımcı bir özet alır.

## Demo

**APK Indir:** [repo/release/app-release.apk](repo/release/app-release.apk)
**Test Cihazi:** Android 8+ · iOS 14+
**Demo Hesap:** `demo@example.com` · `demo123`

![Demo GIF](repo/docs/demo.gif)

> _Demo videoda: yeni bitki ekle → fotoğraf → PlantNet tanıma → tür onayı → otomatik bakım takvimi → 3 günlük hatırlatma simülasyonu → hastalık tespiti (sarı yapraklı bitki fotoğrafı)._

### Ekran Görüntüleri

| Ana Ekran | Bitki Tanıma | Bakım Takvimi | Hastalık Tespiti |
|-----------|-----------|--------------|---------------|
| ![home](repo/docs/screenshots/01-home.png) | ![identify](repo/docs/screenshots/02-identify.png) | ![care](repo/docs/screenshots/03-care.png) | ![disease](repo/docs/screenshots/04-disease.png) |

## Ana Özellikler

- **Fotoğraf ile bitki tanıma** — `image_picker` + PlantNet API; tahmin güveni gösterilir, %50 altında kullanıcıya manuel seçim önerilir
- **150+ bitki kuralı** — Yerel JSON katalog (kapalı alan + açık alan); tür belirlenince otomatik bakım kuralı
- **Akıllı sulama takvimi** — Tür + saksı boyutu + iç/dış mekan + yıl mevsimi; örn. Monstera 5-7 gün, kaktüs 14 gün
- **Hava durumuna duyarlı** — Open-Meteo ile 7 günlük tahmin; yağmur > 3 mm ise sulama atlanır, sıcaklık > 32°C ise ekstra sulama
- **Yerel bildirim hatırlatmaları** — `flutter_local_notifications` ile sabah/akşam saatte uyarı, "bugün sıra X bitkide"
- **Hastalık tespiti** — Plant.id API ile foto analizi; over-watering, kök çürüklüğü, yaprak biti, fungal hastalık tanı önerisi + tedavi adımları
- **Büyüme zaman tüneli** — Aynı açıdan haftalık fotoğraf; uygulama yan yana karşılaştırma + GIF üretir
- **Çoklu bitki + grup** — Salondaki 8, balkondaki 5 bitki; gruplara göre toplu sulama
- **Ofline çalışma** — Tanıma ve hastalık API'leri internet ister; bakım takvimi + hatırlatmalar tamamen offline
- **Sosyal paylaşım** — "İşte 6 aylık Monsteram" GIF olarak Instagram/WhatsApp'a paylaş
- **Bitki ölüm rehberi** _(üzücü ama gerçekçi)_ — kaybedilen bitki için "neden öldü" tahmini + bir sonraki için tavsiye
- **Tatil modu** — "10 gün yokum, komşuma talimat" ekranı, bitki bazında yazılı + görsel rehber
- Dark / Light tema (Material 3)
- Türkçe / İngilizce arayüz (i18n)

## Tech Stack

**Framework:** `Flutter 3.24+`, `Dart 3.5+`
**Mimari:** `Clean Architecture` (Presentation / Domain / Data) — feature-first
**State Management:** `Riverpod 2.x`
**Camera/Picker:** `image_picker 1.x` + `image 4.x` (resize, EXIF temizleme)
**Image Cache:** `cached_network_image 3.x`
**Plant Recognition:** `dio 5.x` → PlantNet REST + Plant.id REST
**Local Storage:** `Hive 4.x` + `path_provider`
**Notifications:** `flutter_local_notifications 17.x`
**Weather:** `dio` + Open-Meteo (anahtarsız REST)
**Routing:** `go_router 14.x`
**Permissions:** `permission_handler 11.x`
**Charts:** `fl_chart 0.68.x` (büyüme grafiği)
**Animations:** `lottie 3.x` (yapraktan damla animasyonu)
**Testing:** `flutter_test` + `mocktail` + `Maestro` (E2E)

> Teknoloji seçimlerinin detaylı gerekçesi: [PROJE-RAPORU.md · Bölüm 7](PROJE-RAPORU.md#7-teknoloji-yığını-tech-stack)

## Mimari

Bu proje **Flutter Clean Architecture** prensiplerine göre 5 ana feature etrafında organize edilmiştir:

```
lib/features/
├── recognition/       # Foto çekme + PlantNet API + tür onayı
├── catalog/           # 150+ bitki kuralı (JSON) + arama
├── care/              # Sulama/güneş/gübre takvimi + akıllı kurallar
├── disease/           # Plant.id API + foto-based tanı
└── timeline/          # Büyüme fotoğrafları + GIF üretimi
```

**Bakım pipeline:**

```
┌──────────────┐  foto    ┌─────────────────┐  tür+conf   ┌──────────────┐
│ image_picker├─────────►│  PlantNet API   ├────────────►│  Kullanıcı   │
│  + crop      │  JPEG    │  (multipart)    │  JSON       │  Onay UI     │
└──────────────┘          └─────────────────┘             └──────┬───────┘
                                                                  │ tür kabul
                                                                  ▼
┌──────────────┐  konum   ┌─────────────────┐  rule       ┌──────────────┐
│ Open-Meteo   ├─────────►│  Care Engine    ├────────────►│  Reminders   │
│ (forecast)   │  weather │  (rule + clima) │  schedule   │  (local notif)│
└──────────────┘          └─────────────────┘             └──────────────┘
```

[Detayli mimari, sequence diyagramlari ve ADR'lar →](repo/docs/ARCHITECTURE.md)

## Kurulum

### Gereksinimler

- Flutter ≥ 3.24 ([flutter.dev](https://flutter.dev/docs/get-started/install))
- Dart ≥ 3.5
- Android Studio / Xcode (emülatör için)
- Android SDK 34 · **min SDK 21**
- iOS 14+ · macOS Xcode 15+
- PlantNet API key (ücretsiz: 500 istek/gün)
- _(Opsiyonel)_ Plant.id API key (hastalık tespiti — 100 istek/ay ücretsiz)
- _(Opsiyonel)_ Firebase projesi (FCM hatırlatma + analytics)

### Adım Adım

```bash
# 1) Repo'yu klonla
git clone https://github.com/13Mehmet13/bitki-hastalik.git
cd bitki-hastalik/repo

# 2) Environment dosyası
cd ..
cp .env.example .env
# .env içine kendi PLANTNET_API_KEY (zorunlu) ve PLANT_ID_API_KEY (opsiyonel) yazın
cd repo

# 3) Bağımlılıkları yükle
flutter pub get

# 4) Hive adapter'larını üret
dart run build_runner build --delete-conflicting-outputs

# 5) Bitki katalog JSON'unu hazırla (150+ tür)
dart run tool/generate_plant_catalog.dart  # offline rule set

# 6) Çalıştır
flutter run --dart-define-from-file=../.env

# (Release APK üretmek için)
flutter build apk --release --dart-define-from-file=../.env
```

İlk açılışta uygulama şu izinleri ister:

- **Kamera** (bitki fotoğrafı çekmek için)
- **Galeriden seçim** (önceden çekilmiş foto)
- **Bildirim** (sulama hatırlatmaları)
- **Konum** (hava durumu için, opsiyonel)

## Test

```bash
# Unit + widget testler
flutter test

# Coverage raporu
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html

# Care engine kural testleri
flutter test test/features/care/

# E2E (Maestro)
maestro test repo/test/flows/identify_and_schedule.yaml
```

> **Test verisi:** `test/fixtures/plants/` içinde 20 farklı bitki fotoğrafı (Monstera, Sansevieria, kaktüs, succulent, çiçekli ev bitkileri, hastalıklı yapraklar) ve PlantNet'in tipik döndürdüğü JSON yanıtları. **Tanıma doğruluğu** bu set üzerinde ölçülür; hedef top-1 ≥ %75, top-5 ≥ %92.

## Klasör Yapısı (bu teslimde)

```
.
├── README.md                   (bu dosya — özet, kurulum, demo)
├── PROJE-RAPORU.md             (uzun form final raporu)
├── PROJE-RAPORU-SABLON.docx    (uzun form final raporu — Word)
├── LICENSE
├── .env.example
└── repo/                       (Flutter kaynak kod)
    ├── README.md
    ├── pubspec.yaml
    ├── lib/                    (Clean Architecture — feature-first)
    ├── android/                (manifest, izinler)
    ├── ios/                    (Info.plist, Podfile)
    ├── test/                   (unit + widget + E2E + bitki foto fixture)
    ├── assets/
    │   ├── plant_catalog.json  (150+ bitki kuralı — offline)
    │   └── icons/              (sulama, güneş, gübre, hastalık ikonları)
    └── docs/                   (mimari, izinler, plant recognition, care schedule, veri modeli)
```

## Roadmap

- [x] V1 — MVP (bu teslim): tanıma, takvim, hatırlatma, hastalık tespiti, zaman tüneli
- [ ] V2 — Cihazda TF Lite modeli ile **offline tanıma** (PlantNet'e bağımlılığı azalt)
- [ ] V3 — Topluluk: kullanıcılar bitki için "ipuçları" paylaşır, beğeni sistemi
- [ ] V4 — Akıllı saksı (BLE) entegrasyonu — toprak nem sensörü ile gerçek zamanlı veri
- [ ] V5 — AR mod: kameradan canlı bitkiye yapraktaki sorun nokta nokta gösterilir

## Yasal & Etik Uyarı

PlantNet API ücretsiz akademik / kişisel kullanım içindir; ticari kullanım için ayrı lisans gerekir (Settings → Hakkında ekranında atıf yapılır). Hastalık tespiti **veteriner / agronom tavsiyesi değildir**, Plant.id'in önerileri istatistiksel — kıymetli bir bitki için profesyonel görüş alınmalıdır.

Yüklenen bitki fotoğrafları varsayılan olarak yalnızca cihazda tutulur. Cloud yedek seçilirse fotoğraflar S3'te şifreli (AES-256) saklanır. Konum bilgisi yalnızca hava durumu sorgusu sırasında kullanılır, **kayıt edilmez**.

## Katkı

Bu proje **BMU1422 Mobil Programlama** dersi kapsamında **Bitlis Eren Üniversitesi** — **Bilgisayar Mühendisliği** bölümünde bir final ödevi olarak geliştirilmiştir.

Ders yürütücüsü: **Dr. Öğr. Üyesi Davut ARI**

Kod katkısı beklenmez; ancak fikir ve geri bildirim için issue açılabilir.

## Lisans

MIT © 2026 **MEHMET ALTIOK** — Tam metin için [LICENSE](LICENSE).

## İletişim

- **Öğrenci:** MEHMET ALTIOK
- **Öğrenci No:** 23080410319
- **E-posta:** mehmetaltiok.ma@gmail.com
- **Ders:** BMU1422 · Mobil Programlama
- **Kurum:** Bitlis Eren Üniversitesi — Mühendislik-Mimarlık Fakültesi

---

<sub>Bu projede [Claude Code](https://claude.com/claude-code) ve [Cursor](https://cursor.sh) gibi AI asistanları kullanılmıştır. Tüm mimari kararlar ve kullanım tercihleri öğrenci tarafından yapılmıştır.</sub>
