<!--
========================================================================
 PROJE RAPORU ŞABLONU — BMU1422 Mobil Programlama
 Bitlis Eren Üniversitesi — Dr. Öğr. Üyesi Davut ARI
========================================================================

 Bu dosya final proje raporunuzun ana iskeletidir. Toplam 13 bölüm var.
 HER BÖLÜMÜ doldurun. Boş bırakılan bölümler puan kaybı getirir.

 Placeholder kuralları:
   {{...}}        → Doldurulacak değişken alan
   [...]          → Sizin yazacağınız açıklama
   TODO:          → Yapılacak iş, silin
   (Rehber: XX)   → İlgili ders haftası index.html'sine gidin (X.Hafta/)

 Yazım stili:
   - Cümleler kısa ve somut olsun.
   - "Hızlı" ≠ "ilk kare < 16ms"; sayı kullanın (FPS, APK size, memory).
   - Her iddianın bir kaynağı olsun (link, kullanıcı alıntısı, veri).
   - Markdown formatı kullanın; kod blokları ```dart```.

 Başarılar!
========================================================================
-->

# Yeşil Asistan — Bitki Bakım Defteri

> **Proje Kodu:** P23 · **Zorluk:** ⭐⭐⭐ Orta · **Tavan Puan:** 35p · **Sunum:** Hafta 1 — 08.05.2026 · 09:00

**Öğrenci:** MEHMET ALTIOK
**Öğrenci No:** 23080410319
**E-posta:** [email adresinizi ekleyin]
**Ders:** BMU1422 Mobil Programlama — *Dr. Öğr. Üyesi Davut ARI*
**Kurum:** Bitlis Eren Üniversitesi — Mühendislik-Mimarlık Fakültesi — Bilgisayar Mühendisliği
**Dönem:** 2025-2026 Bahar
**Son Güncelleme:** {{GG.AA.YYYY}}

---

## İçindekiler

1. [Proje Künyesi](#1-proje-künyesi)
2. [Executive Summary](#2-executive-summary)
3. [Problem ve Motivasyon](#3-problem-ve-motivasyon)
4. [Hedef Kitle ve Persona](#4-hedef-kitle-ve-persona)
5. [Ürün Gereksinimleri (PRD)](#5-ürün-gereksinimleri-prd)
6. [Piyasa ve Rekabet Analizi](#6-piyasa-ve-rekabet-analizi)
7. [Teknoloji Yığını (Tech Stack)](#7-teknoloji-yığını-tech-stack)
8. [Sistem Mimarisi](#8-sistem-mimarisi)
9. [Veri Modeli ve API Tasarımı](#9-veri-modeli-ve-api-tasarımı)
10. [UI/UX Tasarımı](#10-uiux-tasarımı)
11. [Güvenlik, Performans, Test](#11-güvenlik-performans-test)
12. [Maliyet, Gelir Modeli, GTM](#12-maliyet-gelir-modeli-gtm)
13. [Ek: Post-Launch Review](#13-ek-post-launch-review)

---

## 1. Proje Künyesi

| Alan | Değer |
|------|-------|
| Proje Adı | Yeşil Asistan — Bitki Bakım Defteri |
| Proje Kodu | P23 |
| Slogan (1 cümle) | "Bitkinin fotoğrafını çek, bakım takvimi otomatik kurulsun." |
| Kategori | C — Lifestyle / Education |
| Hedef Platform | Android (min SDK 21) · iOS 14+ |
| GitHub | https://github.com/{{KULLANICI_ADI}}/yesil-asistan |
| APK İndir (Release) | [repo/release/app-release.apk](repo/release/app-release.apk) |
| Play Store (opsiyonel) | [*link*] |
| App Store (opsiyonel) | [*link*] |
| Demo Kullanıcı | Email: `demo@example.com` · Şifre: `demo123` |
| Min SDK / Target SDK (Android) | 21 / 34 |
| Min iOS | 14.0 |
| Lisans | MIT |
| Başlangıç | {{YYYY-AA-GG}} |
| Hedef Bitiş | {{YYYY-AA-GG}} |
| Durum | 🟡 Development / 🟢 Launched / 🔵 Maintenance |

### Varsayılan Tech Stack (özet)

| Katman | Teknolojiler |
|--------|--------------|
| Framework | Flutter 3.24+, Dart 3.5+ |
| Mimari | Clean Architecture (Presentation/Domain/Data), feature-first |
| State Management | Riverpod 2.x · _(alternatif: Provider / Bloc / GetX)_ |
| Networking | Dio 5.x + Retrofit · _(alternatif: http paketi)_ |
| Local Storage | Hive 4.x · _(alternatif: SQLite / Drift / Isar / SharedPreferences)_ |
| Routing | go_router 14.x |
| Form/Validation | form_builder 9.x + reactive_forms |
| Testing | flutter_test + mocktail + integration_test + Maestro |
| CI/CD | GitHub Actions + fastlane (opsiyonel) |
| Analitik | Firebase Analytics / Amplitude / Mixpanel |
| Crash Reporting | Sentry / Firebase Crashlytics |
| Backend (opsiyonel) | Firebase / Supabase / Node.js + PostgreSQL |

> Detaylar için Bölüm 7.

---

## 2. Executive Summary

### 2.1 Ne Yapıyoruz?

**Yeşil Asistan**, evinde / balkonunda bitki büyüten ev hanımları, ofis çalışanları, kafelerde "yeşil köşe" sahibi işletmeler ve okul biyoloji öğrencileri için tasarlanmış bir Flutter mobil uygulamasıdır. Bitkinin fotoğrafı çekildiğinde uygulama PlantNet API ile **5 saniye** içinde türü tanır, türe + iklim verisine + saksı boyutuna dayalı **otomatik bakım takvimi** kurar (sulama, ışık, gübre), yerel bildirimle hatırlatma yapar; yapraklarda sararma, lekelenme veya kuruma görüldüğünde Plant.id API ile **hastalık tespiti** sunar. Open-Meteo verisi ile yağmur beklenirse "bugün sulama atla", sıcak hava dalgasında "ekstra sula" akıllı uyarılar verir.

### 2.2 Neden Şimdi?

Türkiye'de pandemi sonrası ev bitki pazarı **3.2 milyar TL** seviyesine çıktı, yıllık büyüme **%18** (Süs Bitkileri Üreticileri Alt Birliği 2024). Ev içi bitki sayısı 18-35 yaş arasında ortalama **5.4 adet** (TÜİK Yaşam Kalitesi Anketi 2024). Plant Parent / Plantum / Picture This gibi global oyuncular **Türkçe destek zayıf** ve **abonelik gerektiren** modellere sahip ($50/yıl); kullanıcı App Store yorumlarında "ücretsiz versiyon hemen hemen işlevsiz" şikâyeti yaygın. PlantNet **akademik ücretsiz tier** sunuyor (500 istek/gün), Open-Meteo tamamen anahtarsız ücretsiz, Flutter cross-platform ile tek geliştirici 6 hafta içinde Android + iOS sürümü çıkarabiliyor.

### 2.3 Başarı Nasıl Görünüyor?

**1. yıl hedef:** 25K MAU (BEÜ Ziraat Fakültesi + İstanbul kafeleri pilot), Play Store 4.4+, 7-gün retention %48, ortalama bitki sayısı 4 adet/kullanıcı, kullanıcı başına haftalık 2 hatırlatma. **3. yıl:** 250K MAU, B2B saksı zinciri (Migros, IKEA dijital reyonu), ücretsiz "Yeşil" + ₺29/ay "Bahçıvan" (sınırsız hastalık tespiti + AR mod) modeli, Play Store + App Store ≥ 4.5, "Lifestyle" kategorisi top 30.

---

## 3. Problem ve Motivasyon

### 3.1 Hangi Probleme Çözüm Getiriyoruz?

[*Problem ifadesi 1-2 paragraf. Teknik değil, insani bir dille.*]

### 3.2 Kanıt: Problem Gerçekten Var Mı?

Sayısal veya alıntı kanıt:

- **İstatistik:** [*örn. "Türkiye'de 2024'te 64M akıllı telefon kullanıcısı var; %87'si günde 3 saatten fazla mobile zaman geçiriyor (Digital 2024 Report, Hootsuite)."*]
- **App Store / Play Store yorumları:** [*3-5 gerçek 1-2 yıldızlı yorumun linki ve alıntısı*]
- **Google Trends:** [*"'deprem uyarı uygulaması' araması 2023'te %780 arttı.*]
- **Reddit / Ekşi Sözlük:** [*3-5 gerçek konu linki*]
- **Kendi kullanıcı mülakatınız (3-5 kişi):** [*özet bulgular*]

### 3.3 Mevcut Çözümler ve Eksikleri

| Mevcut çözüm | Kullanıcıya ne vadeder? | Neden yetersiz? |
|--------------|------------------------|------------------|
| [*Örn. AFAD resmi app*] | Resmi deprem bildirimi | Play Store 2.3/5, offline yok, UX zayıf |
| [*…*] | | |
| [*…*] | | |

### 3.4 Bizim Diferansiyasyonumuz

1. [*Farkımız 1 — ör. "Offline-first: Hive ile son 100 deprem cihazda kalır"*]
2. [*Farkımız 2 — ör. "Gerçek zamanlı harita clustering, <16ms frame time"*]
3. [*Farkımız 3 — ör. "Smart notification: Sadece konumunuza 100km içinde M≥4.0"*]

### 3.5 Kapsam Dışı Bıraktığımız Problemler (Non-Problems)

V1'de çözmeyeceğimiz ama potansiyel olarak çözülebilecek problemler:

- [*Problem 1 — neden şimdi değil*]
- [*Problem 2*]

---

## 4. Hedef Kitle ve Persona

### 4.1 Birincil Segment

[*Bir cümle ile tanımla: "18-45 yaş arası, Marmara/Ege deprem bölgesinde yaşayan, iPhone/Android kullanıcısı, haber sitesine güvenmeyen bireyler".*]

### 4.2 İkincil Segment

[*Opsiyonel ikinci segment — ör. "Afet yönetimi bilim insanları, gazeteciler"*]

### 4.3 Persona Kartları (2 adet)

#### 👩‍💼 Persona 1 — "{{İsim}}"

| Alan | Değer |
|------|-------|
| Yaş / Şehir | [*…*] |
| Rol / Meslek | [*…*] |
| Cihaz / OS | [*iPhone 13, iOS 17 · Samsung S23, Android 14*] |
| Günlük ekran süresi | [*ör. 4.5 sa/gün*] |
| En çok kullandığı app'ler | [*Instagram, WhatsApp, Spotify, Google Maps*] |
| Günlük rutini | [*1-2 cümle*] |
| Ana hedefi | [*…*] |
| Pain points | [*3 madde*] |
| Ürünümüzü ne zaman açar? | [*somut durum — ör. "Yatmadan önce son depremleri kontrol ederken"*] |
| Push notification tolerance | [*Yüksek / Orta / Düşük — günde kaç bildirime tolere eder?*] |
| Motto | *"…"* |

#### 👨‍🎓 Persona 2 — "{{İsim}}"

*(Aynı format)*

### 4.4 Jobs To Be Done (JTBD)

En az 3 JTBD cümlesi:

1. *"When I'm **[durum]**, I want to **[amaç]**, so I can **[sonuç]**."*
2. *"When I'm …"*
3. *"When I'm …"*

### 4.5 Persona'lar Hangi Feature'ları Öncelikli Kullanır?

| Özellik | Persona 1 | Persona 2 |
|---------|-----------|-----------|
| [*Özellik A*] | Çok | Az |
| [*Özellik B*] | Az | Çok |
| [*Özellik C*] | Orta | Orta |

---

## 5. Ürün Gereksinimleri (PRD)

### 5.1 Ana Hedef ve North Star Metric

- **Ana hedef:** [*1 cümle ürün hedefi*]
- **North Star Metric:** [*örn. "Haftalık aktif bildirim alan kullanıcı sayısı" veya "7-günlük retention"*]
- **Destekleyici metrikler:**
  - DAU/MAU oranı (stickiness)
  - Onboarding completion rate
  - Session length (dk)
  - Crash-free users % (hedef: ≥ 99.5%)
  - ANR (App Not Responding) rate (hedef: < 0.1%)

### 5.2 Kapsam

#### In-Scope (V1 — MVP)

1. [*Özellik 1*]
2. [*Özellik 2*]
3. [*…*]

#### Out-of-Scope (V1'de yok, sonra bakarız)

- [*V2'ye ertelenen özellik*]
- [*V3 veya hiç yapmayacağımız*]

### 5.3 Fonksiyonel Gereksinimler (User Stories)

> Format: **[ID]** — As a **[persona]**, I want to **[action]**, so that **[benefit]**.
> **Acceptance Criteria (Given / When / Then)** her story'nin altında.
> Minimum **10 story**.

#### FR-01 — [Özellik Başlığı]

> As a **[persona]**, I want to **[eylem]**, so that **[fayda]**.

**Acceptance Criteria:**
- *Given [önkoşul], When [eylem], Then [sonuç].*
- *Given …, When …, Then …*

**Öncelik:** Must / Should / Could / Won't
**Tahmini efor:** S / M / L / XL

#### FR-02 — [...]

*(Aynı format × 10+ story)*

### 5.4 Non-Functional Requirements

| Kategori | Gereksinim | Nasıl ölçülecek? |
|----------|------------|-------------------|
| Performans | İlk frame < 16ms (60 FPS) | Flutter DevTools — Frame Rendering |
| Performans | Cold start < 2s | Firebase Performance — `_app_start` |
| Performans | API P95 < 500ms | Sentry Performance / Firebase Performance |
| Performans | APK size < 30 MB (split APK) | `flutter build apk --split-per-abi` |
| Performans | Memory idle < 120 MB | Android Studio Profiler |
| Güvenlik | OWASP Mobile Top 10 2024 kontrolleri | manuel checklist + MobSF taraması |
| Erişilebilirlik | WCAG 2.1 AA (mobile) | Accessibility Scanner (Android), Accessibility Inspector (iOS) |
| Uyumluluk | Android 5.0+ (API 21+) · iOS 14+ | Firebase Test Lab |
| Lokalizasyon | TR + [EN?] | Flutter `intl` + .arb dosyaları |
| Offline | Son 100 kayıt cihazda erişilebilir | Airplane mode testi |
| Crash-free | ≥ 99.5% crash-free sessions | Firebase Crashlytics |
| Stores | Play Store rating ≥ 4.2, App Store ≥ 4.0 | Store Console |

### 5.5 Bağımlılıklar ve Riskler

| Bağımlılık | Risk | Azaltma |
|------------|------|---------|
| [*3. parti API — ör. AFAD endpoint*] | Down olursa, rate-limit değişirse | Cache + fallback provider + exponential backoff |
| [*Play Store / App Store review*] | 2-7 gün review süresi | Buffer — release 1 hafta erken tamamla |
| [*Flutter versiyon uyumsuzluğu*] | Paket çakışması | FVM ile versiyon kilidi, `pubspec.lock` commit |
| [*…*] | | |

### 5.6 Açık Sorular

*Şu anda cevabı belli olmayan, sonra karar verilecek konular:*

1. [*Soru 1*]
2. [*Soru 2*]

---

## 6. Piyasa ve Rekabet Analizi

### 6.1 Pazar Büyüklüğü (TAM / SAM / SOM)

- **TAM (Total Addressable Market):** [*Global pazar büyüklüğü — rakam + kaynak*]
- **SAM (Serviceable Available Market):** [*Hizmet verebileceğimiz dilim — ör. Türkiye + MENA Flutter app ekonomisi*]
- **SOM (Serviceable Obtainable Market):** [*1-3 yıl içinde gerçekçi payımız*]

### 6.2 Rakip Analizi (Feature Matrix)

**En az 5 rakip** (Türk + global, Play Store ve App Store'dan):

| Özellik | **Bizim Uygulamamız** | Rakip 1 | Rakip 2 | Rakip 3 | Rakip 4 | Rakip 5 |
|---------|-----------------------|---------|---------|---------|---------|---------|
| Ücretsiz plan | ✅ | ❌ | ✅ | ✅ | ❌ | ✅ |
| iOS desteği | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ |
| Android desteği | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ |
| Offline çalışma | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ |
| Dark mode | ✅ | ✅ | ❌ | ✅ | ❌ | ✅ |
| Tablet layout | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ |
| Play Store puanı | 🔜 | [*4.1*] | [*3.2*] | [*4.5*] | [*2.3*] | [*4.3*] |
| App Store puanı | 🔜 | | | | | |
| İndirme sayısı | 🔜 | [*1M+*] | [*100K+*] | [*500K+*] | [*10M+*] | [*50K+*] |
| [*Fiyat (Pro)*] | [*₺?*] | | | | | |

### 6.3 Detaylı Rakip Profilleri (3 taneyi derinlemesine)

#### Rakip 1: [İsim]

- **Play Store / App Store linki:** [*…*]
- **Kuruluş:** [*Yıl*]
- **İndirme sayısı:** [*Tahmini, Store sayfasından*]
- **Rating ve yorum sayısı:** [*örn. 4.1 / 45K yorum*]
- **Fiyatlandırma:** [*IAP, subscription, ad-supported*]
- **Güçlü yönler:**
  1. [*…*]
  2. [*…*]
  3. [*…*]
- **Zayıf yönler (özellikle 1-3 yıldız yorumlardan):**
  1. [*…*]
  2. [*…*]
  3. [*…*]
- **Screenshots:** *(repo'nuzda `repo/docs/competitors/rakip1-*.png` gibi bir klasöre koyup buraya referans veriniz)*

#### Rakip 2: [...]

*(Aynı format)*

#### Rakip 3: [...]

*(Aynı format)*

### 6.4 SWOT Analizi

```
┌────────────────────────────────────┬────────────────────────────────────┐
│ GÜÇLÜ YÖNLER (Strengths)           │ ZAYIF YÖNLER (Weaknesses)          │
│ - [.]                              │ - [.]                              │
│ - [.]                              │ - [.]                              │
│ - [.]                              │ - [.]                              │
├────────────────────────────────────┼────────────────────────────────────┤
│ FIRSATLAR (Opportunities)          │ TEHDİTLER (Threats)                │
│ - [.]                              │ - [.]                              │
│ - [.]                              │ - [.]                              │
│ - [.]                              │ - [.]                              │
└────────────────────────────────────┴────────────────────────────────────┘
```

### 6.5 Positioning Statement

> **FOR** [*hedef müşteri*]
> **WHO** [*bir ihtiyacı/sorunu var*]
> **OUR PRODUCT IS A** [*mobil uygulama kategorisi*]
> **THAT** [*temel fayda*]
> **UNLIKE** [*birincil rakip*]
> **OUR PRODUCT** [*diferansiasyon*].

---

## 7. Teknoloji Yığını (Tech Stack)

### 7.1 Özet Tablo

| Katman | Teknoloji | Versiyon | Rol |
|--------|-----------|----------|-----|
| UI framework | Flutter | 3.24+ | Cross-platform UI |
| Dil | Dart | 3.5+ | Statik tipli, null-safe |
| Mimari | Clean Architecture | — | Presentation/Domain/Data ayrımı |
| State management | [*Riverpod / Bloc / Provider*] | [*…*] | Reactive state |
| Routing | go_router | 14.x | Declarative navigation + deep link |
| Networking | Dio + Retrofit | 5.x / 4.x | HTTP + code-gen client |
| Local DB | [*Hive / SQLite / Drift / Isar*] | [*…*] | Offline-first cache |
| Secure Storage | flutter_secure_storage | 9.x | Token, sensitive data |
| Form | flutter_form_builder | 9.x | Validation + UI |
| i18n | flutter_localizations + intl | — | TR/EN |
| Image | cached_network_image | 3.x | Caching + placeholder |
| Analytics | Firebase Analytics | [*…*] | Event tracking |
| Crash | Firebase Crashlytics / Sentry | [*…*] | Hata izleme |
| Performance | Firebase Performance | [*…*] | Frame + network metrikleri |
| Push | firebase_messaging | [*…*] | FCM push bildirimi |
| Map | google_maps_flutter / flutter_map | [*…*] | Harita (varsa) |
| Auth | firebase_auth / supabase_auth | [*…*] | Kimlik |
| Deployment (Android) | Play Store Console | — | Prod release |
| Deployment (iOS) | App Store Connect | — | Prod release |
| CI/CD | GitHub Actions | — | Test + build + release |

### 7.2 Her Teknoloji İçin Detay

> Her teknoloji için aşağıdaki şablonu doldurun.
> Minimum: proje adında geçen tüm teknolojiler + seçtiğiniz ek'ler.

---

#### 7.2.1 Flutter 3.24

- **Ne?** Google tarafından geliştirilen, tek kaynaktan iOS + Android + Web + Desktop uygulama yazmaya yarayan UI toolkit.
- **Kategori:** Cross-platform UI framework
- **Neden seçildi (PROJEMİZE ÖZEL):**
  1. [*Gerekçe 1 — ör. "Tek developer, 2 platform, 2 ay süre — Kotlin+Swift ayrı yazmak efor vermez"*]
  2. [*Gerekçe 2 — ör. "Skia render engine 120 Hz ekranlarda stabil 60+ FPS sağlar"*]
  3. [*Gerekçe 3 — ör. "Hot reload ile UI iterasyonu < 500ms"*]
- **Temel özellikler (5-8 madde):**
  - Widget-based declarative UI (`StatelessWidget`, `StatefulWidget`)
  - Skia rendering engine (Impeller geçişi iOS'ta)
  - Hot reload + hot restart (dev experience)
  - Material 3 + Cupertino widget kütüphaneleri
  - Null safety (Dart 2.12+)
  - Platform channel — native iOS/Android API'lara köprü
  - Tree shaking — kullanılmayan kod derleme dışı
- **Projedeki rolü:** [*Somut: "Tüm UI + state + navigation + API client burada yazılır, native katmana sadece Firebase + push için gidilir"*]
- **Alternatifler ve neden seçilmedi:**
  - **Kotlin (native Android):** iOS kapsamı yok → ikinci takım gerekir
  - **React Native:** JS bridge overhead'i 60 FPS altında kalabilir, animasyon titreme
  - **Native iOS (SwiftUI) + Android (Jetpack Compose) ayrı:** 2x efor
- **Trade-off'lar / Dezavantajlar:**
  - APK size baseline ~7 MB (native'den ~4 MB fazla)
  - Yeni iOS/Android API'lar için wrapper gecikmesi
- **Öğrenme kaynakları:**
  - Resmi doc: https://docs.flutter.dev
  - [Flutter Samples](https://github.com/flutter/samples)
  - [flutter.dev/cookbook](https://docs.flutter.dev/cookbook)

---

#### 7.2.2 [*State Management — Riverpod/Bloc/Provider*]

*(Aynı format)*

---

#### 7.2.3 [*Local Storage — Hive/SQLite/Drift*]

*(Aynı format)*

---

#### 7.2.4 Dio + Retrofit

*(Aynı format)*

---

#### 7.2.5 go_router

*(Aynı format)*

---

*(… projenizdeki tüm önemli teknolojiler için tekrarlayın)*

### 7.3 Reddedilen Teknoloji Kararları

Düşünüp **seçmediğiniz** teknolojiler — neden?

| Aday | Kategori | Neden seçmedik |
|------|----------|----------------|
| [*Ör. GetX*] | State management | Global singleton pattern, Riverpod'un compile-time güvenliği yok |
| [*Ör. SQLite (raw)*] | Local DB | Hive daha hızlı NoSQL — bizim use case'de ilişkisel yapı şart değil |
| [*…*] | | |

### 7.4 Tech Stack Mimari Kararı (ADR Özeti)

En kritik 2-3 teknoloji kararı için ADR özeti (detaylı sürümler `repo/docs/adr/` altında):

- **ADR-001:** [*Örn. "State management olarak Riverpod seçilmesi"*]
- **ADR-002:** [*Örn. "Offline-first için Hive tercih edilmesi"*]
- **ADR-003:** [*…*]

---

## 8. Sistem Mimarisi

### 8.1 Yüksek Seviye Mimari (C4 — Level 1: Context)

```mermaid
flowchart LR
    User(("👤 Son Kullanıcı<br/>Android/iOS"))
    App["<b>{{PROJE ADI}}</b><br/>Flutter App"]
    Backend[("Backend API<br/>REST/GraphQL")]
    FCM[("Firebase Cloud Messaging<br/>Push Notification")]
    ThirdParty[("3rd Party API<br/>{{örn. AFAD, Google Maps}}")]

    User -->|"Dokunmatik etkileşim"| App
    App -->|"HTTPS + JWT"| Backend
    App <-->|"Push token + message"| FCM
    App -->|"Read-only data"| ThirdParty
    Backend -->|"FCM send"| FCM
    FCM -.->|"Notification"| User
```

*[Bu diyagramı repo'nuzda `repo/docs/diagrams/c4-context.png` gibi bir konuma PNG olarak da export edin.]*

### 8.2 Container Seviyesi (C4 — Level 2)

```mermaid
flowchart TD
    subgraph Mobile["📱 Flutter App"]
        UI["Presentation Layer<br/>(Screens + Widgets)"]
        SM["State Management<br/>(Riverpod/Bloc)"]
        Domain["Domain Layer<br/>(Entities + UseCases + Abstract Repo)"]
        Data["Data Layer<br/>(Repository Impl + DataSources)"]
        Cache[("Local Cache<br/>Hive / SQLite")]
    end
    API[("Backend REST API")]
    Cloud[("Cloud Services<br/>Firebase")]

    UI --> SM
    SM --> Domain
    Domain -.abstract.-> Data
    Data --> Cache
    Data -->|"HTTPS"| API
    Data --> Cloud
```

*[Repo'da `repo/docs/diagrams/c4-container.png` olarak saklayın.]*

### 8.3 Clean Architecture Katman Sorumlulukları

| Katman | Sorumluluk | Flutter/Dart | Kural |
|--------|-----------|--------------|-------|
| **Presentation** | UI render, kullanıcı input'u, state dinleme | `Widget`, `Consumer`, `StateNotifier` | Domain'e bağımlı — Data'yı **bilmez** |
| **Domain** | İş kuralları, use case, Entity | Saf Dart (hiç Flutter import'u yok!) | Hiçbir katmana bağımlı değil |
| **Data** | API, DB, cache, mapper | `Dio`, `Hive`, JSON serialization | Domain'deki abstract Repo'yu implement eder |

**Bağımlılık yönü:** Presentation → Domain ← Data (Domain her iki taraftan bağımsız)

### 8.4 Önemli Akışlar (Sequence Diagrams)

#### 8.4.1 Akış — Kullanıcı Girişi (Login)

```mermaid
sequenceDiagram
    participant U as Kullanıcı
    participant W as LoginScreen
    participant P as AuthProvider
    participant R as AuthRepository
    participant DS as AuthRemoteDataSource
    participant API as Backend API
    participant SS as SecureStorage

    U->>W: Email + şifre gir → "Giriş Yap"
    W->>P: login(email, password)
    P->>R: login(email, password)
    R->>DS: postLogin(email, password)
    DS->>API: POST /auth/login
    API-->>DS: 200 {access_token, refresh_token}
    DS-->>R: AuthDto
    R->>SS: save(token)
    R-->>P: User entity
    P-->>W: state = Authenticated
    W->>U: navigate(/home)
```

#### 8.4.2 Akış — Offline-First Veri Okuma

```mermaid
sequenceDiagram
    participant W as Widget
    participant P as Provider
    participant R as RepoImpl
    participant L as LocalDS (Hive)
    participant N as RemoteDS (Dio)

    W->>P: watch(dataProvider)
    P->>R: getData()
    R->>L: fetchCached()
    L-->>R: CachedData (or empty)
    R-->>P: emit(cached)
    P-->>W: render cached
    R->>N: fetchFresh()
    alt Online
        N-->>R: FreshData
        R->>L: save(fresh)
        R-->>P: emit(fresh)
        P-->>W: re-render
    else Offline
        N-->>R: NetworkError
        R-->>P: keep cached
    end
```

#### 8.4.3 Akış — [*Örn. Push Notification Alımı*]

*[Sizin projenize özel önemli akış]*

### 8.5 Deployment Topology

[*Diyagram: production'da bileşenler nerede (store, CDN, API, DB, FCM)?*]

```
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐
│  Play Store     │     │  App Store       │     │                 │
│  (Android APK)  │     │  (iOS IPA)       │     │                 │
└────────┬────────┘     └────────┬─────────┘     │                 │
         │                        │                │   Supabase      │
         ▼                        ▼                │   PostgreSQL    │
┌─────────────────────────────────────────┐     │   (eu-central)  │
│       Android / iOS Cihazları           │────►│                 │
│      (Flutter App + Hive cache)         │     └─────────────────┘
└────────┬────────────────────────────────┘              ▲
         │                                                │
         ▼                                                │
┌─────────────────┐     ┌──────────────────┐             │
│  Firebase FCM   │     │  Firebase Auth   │─────────────┘
│  (Push)         │     │  (JWT)           │
└─────────────────┘     └──────────────────┘
```

### 8.6 Mimari Kararlar (ADR'lar)

En az **3 ADR** yazın. Her biri `ADR-00X-[kısa-ad].md` formatında `repo/docs/adr/` alt klasöründe ayrı dosya:

- **ADR-001:** [*Başlık — ör. "Clean Architecture + feature-first klasör yapısı"*] — özet
- **ADR-002:** [*Başlık — ör. "State management olarak Riverpod seçimi"*] — özet
- **ADR-003:** [*Başlık — ör. "Offline-first için Hive tercih edilmesi"*] — özet

### 8.7 Katlama / Ölçekleme Planı

| Kullanıcı yükü | Aksiyon |
|----------------|---------|
| 0 - 1K MAU | Firebase free tier + Supabase free yeter |
| 1K - 10K | Firebase Blaze plan, Remote Config, Crashlytics |
| 10K - 100K | CDN (Cloudflare) static asset, backend horizontal scale |
| 100K+ | Dedicated BE, read replica, multi-region |

---

## 9. Veri Modeli ve API Tasarımı

### 9.1 Local DB Şeması (Hive / SQLite)

Mobile uygulamada kullanılan lokal cache / offline veri yapısı:

#### Hive Box: `user_box`

```dart
@HiveType(typeId: 0)
class UserHive extends HiveObject {
  @HiveField(0) late String id;
  @HiveField(1) late String email;
  @HiveField(2) String? name;
  @HiveField(3) late DateTime lastSyncAt;
}
```

#### Hive Box: `{{cache_box}}`

*(Aynı format — projedeki tüm Hive box'lar için tekrarlayın)*

### 9.2 Backend Veritabanı (eğer varsa)

#### ER Diyagram

```mermaid
erDiagram
    USERS ||--o{ SESSIONS : has
    USERS ||--o{ NOTIFICATIONS : receives
    USERS {
        uuid id PK
        string email UK
        string password_hash
        timestamp created_at
    }
    SESSIONS {
        uuid id PK
        uuid user_id FK
        string device_token
        string platform
        timestamp expires_at
    }
```

*[ERD görselinizi `repo/docs/diagrams/erd.png` olarak da saklayın.]*

#### Table: `users`

| Kolon | Tip | Null? | Default | Index | Açıklama |
|-------|-----|-------|---------|-------|----------|
| id | UUID | ❌ | gen_random_uuid() | PK | |
| email | VARCHAR(255) | ❌ | — | UNIQUE | Lowercase, email validation |
| password_hash | VARCHAR(60) | ❌ | — | — | bcrypt 12 rounds |
| name | VARCHAR(100) | ✅ | NULL | — | |
| device_token | VARCHAR(255) | ✅ | NULL | — | FCM token |
| platform | VARCHAR(10) | ✅ | NULL | — | 'ios' \| 'android' |
| created_at | TIMESTAMPTZ | ❌ | NOW() | — | |
| updated_at | TIMESTAMPTZ | ❌ | NOW() | — | ON UPDATE trigger |

#### Table: `{{table_2}}`

*(Aynı format)*

### 9.3 Index Stratejisi

| Tablo | Index | Amaç |
|-------|-------|------|
| users | email (unique) | login hızlı |
| notifications | (user_id, read_at, created_at DESC) | unread + chronological |
| [*…*] | | |

### 9.4 API Tasarımı (REST / GraphQL)

#### 9.4.1 Authentication

**POST** `/api/auth/register`

Request:
```json
{ "email": "user@example.com", "password": "secret123", "name": "Ali", "device_token": "fcm_token", "platform": "android" }
```

Response 201:
```json
{
  "user": { "id": "uuid", "email": "...", "name": "Ali" },
  "access_token": "...",
  "refresh_token": "..."
}
```

Errors: 400 (validation), 409 (email exists)

---

**POST** `/api/auth/login`

*(aynı format)*

---

#### 9.4.2 [Resource Name] CRUD

**GET** `/api/[resources]?page=1&limit=20&since=timestamp`

Query params, response shape, errors…

**POST** `/api/[resources]`

**GET** `/api/[resources]/:id`

**PATCH** `/api/[resources]/:id`

**DELETE** `/api/[resources]/:id`

---

*(Tüm endpoint'leriniz için tekrarlayın — minimum 8 endpoint)*

### 9.5 OpenAPI Spec

OpenAPI 3.1 formatında spec'i `repo/openapi.yaml` dosyasına ekleyin.
Görüntüleme: Scalar veya Swagger UI.

### 9.6 Rate Limiting Politikası

| Endpoint grubu | Limit |
|----------------|-------|
| Auth (login/register) | 5/dk/IP |
| API okuma | 100/dk/kullanıcı |
| API yazma | 30/dk/kullanıcı |
| Push token refresh | 10/saat/cihaz |

### 9.7 Cihaz API / Platform İzinleri

Uygulamanın isteyeceği tüm runtime permission'lar:

| Platform | Permission | Amaç | Runtime isteme akışı |
|----------|-----------|------|----------------------|
| Android | `INTERNET` | API çağrısı | Install-time |
| Android | `ACCESS_FINE_LOCATION` | [*ör. yakındaki depremler*] | İlk kullanımda, açıklayıcı modal |
| Android | `POST_NOTIFICATIONS` (API 33+) | Push bildirimi | İlk login sonrası |
| Android | `CAMERA` | [*ör. QR okuma*] | Özellik öncesi |
| iOS | `NSLocationWhenInUseUsageDescription` | Konum | Info.plist + runtime |
| iOS | `NSCameraUsageDescription` | Kamera | Info.plist + runtime |
| iOS | `UIBackgroundModes: remote-notification` | FCM | Info.plist |

### 9.8 Offline Senkronizasyon Stratejisi

- **Read:** Hive-first → paralelde API çağrısı → cache güncelle
- **Write:** Optimistic UI → queue'ya yaz → connectivity gelince flush
- **Conflict resolution:** Last-write-wins (server timestamp otoriter)
- **Cache TTL:** 24 saat (yapılandırılabilir)

---

## 10. UI/UX Tasarımı

### 10.1 Navigation Mimarisi

```
App Shell (BottomNavigationBar veya NavigationRail)
├── /home              # Ana sekme (feed)
│   ├── /home/:id      # Detay
│   └── /home/search   # Arama
├── /favorites         # Favoriler
├── /notifications     # Bildirimler
├── /settings          # Ayarlar
│   ├── /settings/account
│   ├── /settings/theme
│   └── /settings/about
└── /auth              # Login + Register stack
    ├── /auth/login
    └── /auth/register
```

Deep link örneği: `https://{{domain}}/app/home/123` → `/home/:id`

### 10.2 User Flow (Ana Akışlar)

#### Akış 1 — İlk Açılış ve Onboarding

```mermaid
flowchart LR
    A(App Launch) --> B{İlk kez mi?}
    B -->|Evet| C(3 sayfa onboarding)
    B -->|Hayır| D{Login var mı?}
    C --> E(Permission req.<br/>location + notif)
    E --> F(Sign up / Login)
    D -->|Evet| G(Home)
    D -->|Hayır| F
    F --> G
```

*[User flow görselinizi `repo/docs/diagrams/user-flow-1.png` olarak saklayın.]*

#### Akış 2 — [*Projenize özel akış*]

### 10.3 Design System

#### Material 3 Tema

```dart
final lightTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: {{seedColor}}, // ör. Color(0xFF006494)
    brightness: Brightness.light,
  ),
  useMaterial3: true,
);

final darkTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: {{seedColor}},
    brightness: Brightness.dark,
  ),
  useMaterial3: true,
);
```

#### Renk Paleti (seedColor'dan türetilen)

```
Primary:         #..
OnPrimary:       #..
PrimaryContainer:#..
Secondary:       #..
Surface:         #..
OnSurface:       #..
Error:           #..
```

#### Tipografi (Material 3 TextTheme)

| Seviye | Boyut / Line-height / Ağırlık |
|--------|-------------------------------|
| displayLarge | 57/1.12/400 |
| headlineMedium | 28/1.28/400 |
| titleLarge | 22/1.27/500 |
| bodyLarge | 16/1.5/400 |
| bodyMedium | 14/1.43/400 |
| labelLarge | 14/1.43/500 |

Font: [*Inter / Roboto / Poppins / system default*]

#### Spacing ve Layout

- 8-point grid: 4, 8, 12, 16, 24, 32, 48 px
- Safe area: Her ekranda `SafeArea` wrapper
- Dokunmatik hedef minimum: **48×48 dp** (Material 3 önerisi)

#### Component Kütüphanesi

- **Material 3** (dahili): `FilledButton`, `OutlinedButton`, `NavigationBar`, `SnackBar`, `Dialog`
- **Paket:** [*örn. `flutter_animate`, `shimmer` (loading), `animations` (Hero)*]
- **Kendi yazdığınız atomic component'ler:** `AppButton`, `AppTextField`, `AppCard`, `AppEmptyState`

### 10.4 Wireframe'ler (Low-Fi)

Ekran başına 1 wireframe (`repo/docs/wireframes/` altına koyup buraya ekleyin):

- [ ] Splash
- [ ] Onboarding (3 sayfa)
- [ ] Login / Register
- [ ] Home — boş (empty state)
- [ ] Home — dolu (seed data)
- [ ] Detay ekranı
- [ ] Settings
- [ ] Hata ekranı (offline, 404, validation)

### 10.5 Mockup'lar (Hi-Fi)

Mockup'ları `repo/docs/mockups/` klasörüne koyup buraya ekleyin. Figma linki:

🔗 **Figma:** [*link*]

### 10.6 Responsive — Cihaz Boyutları

| Cihaz sınıfı | Genişlik | Layout |
|--------------|----------|--------|
| Compact phone | < 360 dp | Tek kolon, BottomNav |
| Normal phone | 360-600 dp | Tek kolon, BottomNav |
| Tablet | 600-900 dp | 2 kolon (master-detail), NavigationRail |
| Foldable (unfolded) | 900+ dp | 3 kolon (list-detail-extra), NavigationRail |
| Landscape phone | h < 480 dp | Yatay layout, kompakt header |

Flutter'da: `LayoutBuilder` + `MediaQuery` + `NavigationRail`/`BottomNavigationBar` switch.

### 10.7 Erişilebilirlik (a11y) Notları

- [ ] Kontrast ≥ 4.5:1 (normal metin), 3:1 (büyük metin) — Accessibility Scanner
- [ ] Tüm interaktif widget'lara `Semantics` etiketi (`label`, `hint`)
- [ ] Dokunmatik hedef ≥ 48×48 dp
- [ ] Font size user preference respect (`MediaQuery.textScaler`)
- [ ] Focus ring / selection görünür
- [ ] Screen reader (TalkBack / VoiceOver) ile tam gezinti
- [ ] `prefers-reduced-motion` respect: `MediaQuery.disableAnimations`
- [ ] Renk tek başına anlam taşımasın (ikon + metin + renk üçlüsü)

**Test:** Android Accessibility Scanner + iOS Accessibility Inspector — 0 kritik hata.

### 10.8 Micro-interactions ve Animasyonlar

| Etkileşim | Süre | Easing | Flutter API |
|-----------|------|--------|-------------|
| Buton basma ripple | 200ms | default | `InkWell` / `InkResponse` |
| Sayfa geçişi | 300ms | easeInOutCubic | `PageRouteBuilder` veya `Hero` |
| Bottom sheet açılış | 250ms | easeOut | `showModalBottomSheet` |
| SnackBar toast | 4s visible + 200ms fade | — | `ScaffoldMessenger` |
| Form submit loading | — | — | `CircularProgressIndicator` in button |
| Liste item hover/press | 150ms | ease | `AnimatedContainer` |
| Pull-to-refresh | — | — | `RefreshIndicator` |

### 10.9 Boş / Yükleniyor / Hata Durumları

Her ana ekran için 3 durum şartı:

| Ekran | Empty | Loading | Error |
|-------|-------|---------|-------|
| Home | `AppEmptyState` illustration + "Henüz içerik yok" + CTA | `Shimmer` skeleton kartlar × 5 | "Yüklenemedi, tekrar dene" + retry butonu |
| Search results | "Sonuç bulunamadı, farklı terim deneyin" | Linear progress | "Arama başarısız" |
| Detail | — | Skeleton detail | 404: "İçerik bulunamadı" / 500: "Sunucu hatası" |
| Profile | — | Skeleton avatar + fields | "Profil yüklenemedi" |

### 10.10 Dark Mode

- `ThemeMode.system` default (kullanıcı cihaz ayarlarına uysun)
- Settings'ten manuel override: Light / Dark / System
- Tüm renkler `ColorScheme` üzerinden — hard-coded hex yok
- Görsel asset'ler: dark varyantları opsiyonel (`assets/images/dark/*`)

---

## 11. Güvenlik, Performans, Test

### 11.1 Güvenlik (OWASP Mobile Top 10 2024)

**Uygulanan kontroller:**

- [ ] **Secure Storage:** Access token + refresh token `flutter_secure_storage` (Android Keystore / iOS Keychain)
- [ ] **Sertifika pinning:** Dio `CertificatePinningInterceptor` — public key pin
- [ ] **Root/Jailbreak detection:** `flutter_jailbreak_detection` — prod build'de uyarı
- [ ] **Code obfuscation:** `flutter build --obfuscate --split-debug-info=build/symbols`
- [ ] **ProGuard / R8** (Android) minification + shrinkResources
- [ ] **Deep link validation:** `assetlinks.json` (Android App Links) + Universal Links (iOS)
- [ ] **Input validation:** `flutter_form_builder` + Dart regex
- [ ] **SQL injection koruma:** Parametrized queries (Hive ORM'süz, SQLite varsa prepared)
- [ ] **XSS:** Flutter'da DOM yok — ancak `webview_flutter` kullanıyorsanız `JavascriptMode.disabled` default
- [ ] **CSRF:** Mobil'de cookie yerine Bearer token — CSRF yok
- [ ] **HTTPS zorunlu:** `android:usesCleartextTraffic="false"` + iOS ATS
- [ ] **Permission minimum:** Sadece gerçekten gereken permission'lar, runtime istenir
- [ ] **.env / secret sızıntısı:** `.env` gitignore, build-time `--dart-define`
- [ ] **KVKK:** Gizlilik politikası, hesap silme, veri export, consent

**OWASP Mobile Top 10 2024 Tablosu:**

| # | Risk | Uygulamam |
|---|------|-----------|
| M1 | Improper Credential Usage | Secure Storage + JWT 15dk + refresh 7g |
| M2 | Inadequate Supply Chain Security | `pubspec.lock` commit, Dependabot, `flutter pub outdated` haftalık |
| M3 | Insecure Authentication/Authorization | Server-side authz her endpoint, client sadece token taşır |
| M4 | Insufficient Input/Output Validation | form_builder + server-side re-validation |
| M5 | Insecure Communication | TLS 1.2+, certificate pinning, no cleartext |
| M6 | Inadequate Privacy Controls | KVKK compliance, consent modal, data minimization |
| M7 | Insufficient Binary Protection | Code obfuscation + ProGuard + split-debug-info |
| M8 | Security Misconfiguration | `debug: false` prod, exported activity whitelist |
| M9 | Insecure Data Storage | Secure Storage for token, Hive encrypted for sensitive |
| M10 | Insufficient Cryptography | Platform native (Keystore/Keychain), asla kendi crypto |

### 11.2 Performans

**Hedefler:**

| Metrik | Hedef | Ölçüm aracı |
|--------|-------|-------------|
| Cold start (Android) | < 2.0s | Firebase Performance — `_app_start` |
| Warm start | < 500ms | Flutter DevTools |
| İlk frame render | < 16ms (60 FPS) | DevTools — Frame rendering chart |
| Jank (missed frames) | < %1 | DevTools |
| APK size (split ABI) | < 30 MB | `flutter build apk --split-per-abi` |
| App Bundle indirme (Play) | < 40 MB | Play Console |
| IPA size | < 60 MB | Xcode → Product → Archive |
| Memory (idle) | < 120 MB | Android Studio Profiler |
| Memory (heavy) | < 300 MB | Profiler |
| ANR rate (Android) | < 0.1% | Play Console Vitals |
| Crash-free sessions | ≥ 99.5% | Firebase Crashlytics |
| Battery (1 saat) | < %3 | Android Battery Historian / iOS MetricKit |
| API P95 | < 500ms | Sentry / Firebase Performance |

**Optimizasyonlar:**

- [ ] **Widget rebuild minimize:** `const` constructor, `Selector`/`context.select`, key strategy
- [ ] **Lazy loading:** `ListView.builder` (ListView yerine), `CustomScrollView` slivers
- [ ] **Image optimization:** `cached_network_image`, WebP format, `flutter_image_compress`
- [ ] **Code splitting:** Deferred imports (`deferred as`), feature'ı lazy load
- [ ] **Tree shaking:** Release build otomatik — `--obfuscate` ile beraber
- [ ] **Font subsetting:** `flutter build --tree-shake-icons` (Material icons)
- [ ] **ProGuard/R8:** Android release minification
- [ ] **Isolate kullanımı:** Ağır işlem (JSON parse, image process) → `compute()`
- [ ] **DB index:** Hive'da query için composite key, SQLite'da `CREATE INDEX`
- [ ] **Connection pooling:** Dio base client tek instance (DI ile)
- [ ] **Debouncing:** Search input için `Timer(Duration(milliseconds: 300))`

### 11.3 Test Stratejisi — Hibrit Yaklaşım

Bu projede **3 katmanlı test piramidi** uygulanır:

```
         ┌─ E2E (Maestro YAML) ──────┐
         │  ~5 happy path test        │
         │  + Claude davranış review  │  ← Hibrit
         ├────────────────────────────┤
         │  Integration (widget test) │
         │    ~10 UI entegrasyon      │
         ├────────────────────────────┤
         │     Unit (flutter_test)    │
         │   ~30 entity/repo/provider │
         └────────────────────────────┘
                      +
    Claude Kod İnceleme (Clean Arch uyumu)  ← Hibrit
```

**Coverage hedefi:** %70+ overall, %90 domain/ ve core/.

**Çalıştırma:**
```bash
# Unit + Widget testleri
flutter test
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html

# E2E (Maestro)
maestro test repo/test/flows/login.yaml
maestro test repo/test/flows/  # tüm flow'lar

# Integration test (cihazda/emülatörde)
flutter test integration_test/
```

**Unit test örnek yapı:**
```dart
// test/features/deprem/domain/usecases/get_earthquakes_test.dart
void main() {
  late MockDepremRepository mockRepo;
  late GetEarthquakes useCase;

  setUp(() {
    mockRepo = MockDepremRepository();
    useCase = GetEarthquakes(mockRepo);
  });

  test('cached deprem list dönmeli', () async {
    when(() => mockRepo.getAll()).thenAnswer((_) async => tList);
    final result = await useCase();
    expect(result, Right(tList));
    verify(() => mockRepo.getAll()).called(1);
  });
}
```

**CI'da:** Her PR'da `flutter analyze` + `flutter test` + Maestro E2E + Claude review.

**Manuel test ekran görüntüleri:** `repo/docs/tests/` altına koyabilirsiniz.

### 11.4 Hibrit Test Değerlendirmesi (Bu Ders İçin)

Bu projede değerlendirme **Maestro otomatik testleri + Claude davranış review + Claude kod review** olarak 3 kaynaklı yapılır. Detay: [`mobile/test-pipeline/seri-2/rubric.md`](../../test-pipeline/seri-2/rubric.md)

Toplam puan: **15 baz + 2 bonus (Clean Architecture)** = **17 tavan**

---

## 12. Maliyet, Gelir Modeli, GTM

### 12.1 Business Model Canvas

| Blok | İçerik |
|------|--------|
| **Customer Segments** | [*birincil + ikincil segment*] |
| **Value Propositions** | [*3 ana değer önermesi*] |
| **Channels** | Play Store ASO, App Store ASO, SEO landing page, TikTok/Instagram reels |
| **Customer Relationships** | Self-service + in-app feedback + email support |
| **Revenue Streams** | [*Freemium IAP / Subscription / Ad-supported / Sponsored content*] |
| **Key Resources** | Firebase quota, developer zamanı, App Store Developer hesabı ($99/yıl) |
| **Key Activities** | Uygulama geliştirme, ASO, push campaign, beta test (TestFlight/Internal Track) |
| **Key Partners** | Firebase, RevenueCat (IAP), Sentry, Play Store, App Store |
| **Cost Structure** | Developer hesapları + altyapı + 3. parti servisler + marketing |

### 12.2 Gelir Modeli

**Seçtiğimiz model:** [*Freemium / Subscription / Usage-based / Ad-supported*]

**Neden bu model?** [*2-3 cümle gerekçe*]

**Fiyat tablosu (IAP / Subscription):**

| Plan | Fiyat | İçerik |
|------|-------|--------|
| Free | ₺0 | [*günde 10 sorgu, reklamlı*] |
| Pro (aylık) | ₺29.99/ay | [*sınırsız, reklamsız, premium feature*] |
| Pro (yıllık) | ₺299/yıl | [*2 ay bedava*] |
| Lifetime | ₺799 | [*tek seferlik, ömürlük*] |

**Store ücreti:** Play Store %15 (ilk yıl subscription), App Store %15 (Small Business Program)

**Rakip fiyat kıyaslaması:**

| Rakip | Free | Pro/Ay | Pro/Yıl |
|-------|------|--------|---------|
| Rakip 1 | | | |
| Rakip 2 | | | |
| **Biz** | | | |

### 12.3 Maliyet Tahmini

#### 12.3.1 Tek Seferlik Geliştirme (freelance karşılığı)

- Tahmini adam-saat: **{{___}}** saat
- Saatlik ücret (junior Flutter dev): ₺500
- **Toplam geliştirme:** **₺{{___}}**

#### 12.3.2 Aylık Altyapı — MVP

| Bileşen | Sağlayıcı | Aylık |
|---------|-----------|-------|
| Apple Developer | Apple | $99/yıl ≈ ₺275/ay |
| Google Play Developer | Google | $25 tek seferlik |
| Backend hosting | [*Supabase free / Railway*] | ₺0-300 |
| Firebase (Spark) | Google | ₺0 (free tier) |
| Domain + SSL | .app TLD | ₺600/yıl ≈ ₺50/ay |
| Sentry | Sentry | ₺0 (free tier, 5K event) |
| RevenueCat (IAP) | RevenueCat | ₺0 (≤$10K MTR) |
| **TOPLAM** | | **~₺300-700/ay** |

#### 12.3.3 Aylık Altyapı — 10K Aktif Kullanıcı

| Bileşen | Aylık |
|---------|-------|
| Backend (upgraded) | ₺800 |
| Firebase Blaze (analytics, FCM, crashlytics) | ₺500 |
| Sentry (paid) | ₺800 |
| RevenueCat (%1 revenue share) | [*…*] |
| Push campaign platform (OneSignal) | ₺0-400 |
| **TOPLAM** | **~₺2.500-4.000/ay** |

#### 12.3.4 1. Yıl TCO

- Geliştirme: ₺{{___}}
- 12 ay altyapı (ortalama): ₺{{___}}
- Apple Developer: ₺3.300/yıl
- Play Developer: ₺800 (tek seferlik)
- Pazarlama (ilk 3 ay ASO + kampanya): ₺{{___}}
- **Toplam:** ~₺{{___}}

### 12.4 Unit Economics (Tahmini)

- **ARPU (Pro plan için):** ₺{{___}}/ay
- **ARPPU (Paying users):** ₺{{___}}
- **Conversion Free→Pro:** %{{___}} (App ekonomisi ortalama %2-5)
- **Gross Margin:** %{{___}} (Store %15 + altyapı sonrası)
- **Tahmini aylık Churn:** %{{___}}
- **LTV:** ARPPU × Gross Margin / Churn = ₺{{___}}
- **Tahmini CAC (App install ads):** ₺{{___}}
- **LTV / CAC:** {{___}} (≥ 3 sağlıklı)
- **Payback period:** {{___}} ay

### 12.5 3-Yıllık Gelir Projeksiyonu

| Metrik | Yıl 1 | Yıl 2 | Yıl 3 |
|--------|-------|-------|-------|
| MAU | | | |
| DAU/MAU | | | |
| Paying users (%) | | | |
| MRR (ay sonu) | | | |
| ARR | | | |
| Play Store rating | | | |
| App Store rating | | | |
| Brüt kâr | | | |

**Varsayımlar:** [*büyüme hızı, conversion, churn tahminleri*]

### 12.6 Go-to-Market (GTM) Stratejisi

#### 12.6.1 İlk 100 Kullanıcı Nereden?

1. [*Kanal 1 — ör. "BEÜ Bilgisayar Mühendisliği WhatsApp grupları (500+ öğrenci)"*]
2. [*Kanal 2 — ör. "Reddit r/Turkey + r/TurkishMobileApps paylaşım"*]
3. [*Kanal 3 — ör. "Product Hunt Türkiye launch"*]

#### 12.6.2 Launch Planı

| Hafta | Kanal | Aksiyon |
|-------|-------|---------|
| T-3 | Hazırlık | Internal Track + TestFlight beta (20 kullanıcı) |
| T-2 | Store Assets | Screenshot 8 dil, video 30 sn, açıklama ASO'lu |
| T-1 | Teaser | LinkedIn + Instagram + X teaser postları |
| T=0 | Launch | Play Store + App Store yayına gir, Product Hunt |
| T+1 | Content | Blog yazısı (medium.com), YouTube demo |
| T+2 | Feedback | İlk 20 yoruma cevap, crashlytics takibi, hotfix |
| T+4 | ASO iterasyon | Keyword + ikon + screenshot A/B testi |

#### 12.6.3 ASO (App Store Optimization)

- **Ana keyword:** [*örn. "deprem", "earthquake tracker"*]
- **İkincil keyword'ler:** [*5-10 adet*]
- **Başlık (30 karakter):** [*…*]
- **Alt başlık / Kısa açıklama (80 karakter):** [*…*]
- **Uzun açıklama:** İlk 3 satır en kritik — CTA + değer önermesi
- **Screenshots:** 8 görsel, ilk 3'ü story anlatır (problem → çözüm → sonuç)
- **Preview video:** 30 sn, sessiz çalışır, altyazılı

#### 12.6.4 Growth Loops

[*Viral mekanizmalar: referral kodu, paylaşılan link, widget, tweet-to-download, …*]

---

## 13. Ek: Post-Launch Review

*Projeyi bitirdikten sonra 1-2 gün dinlenip bu bölümü yazın.*

### 13.1 Neyi İyi Yaptım?

1. [*…*]
2. [*…*]
3. [*…*]

### 13.2 Neyi Keşke Farklı Yapsaydım?

1. [*…*]
2. [*…*]

### 13.3 En Büyük 3 Zorluk ve Çözümü

1. **Zorluk:** [*…*] — **Çözüm:** [*…*]
2. **Zorluk:** [*…*] — **Çözüm:** [*…*]
3. **Zorluk:** [*…*] — **Çözüm:** [*…*]

### 13.4 Öğrendiğim 5 Yeni Şey

1. [*…*]
2. [*…*]
3. [*…*]
4. [*…*]
5. [*…*]

### 13.5 Bu Projeyi Gerçek Ürüne Dönüştürürsem Sıradaki 3 Adım

1. [*…*]
2. [*…*]
3. [*…*]

### 13.6 Kullandığım Yapay Zeka Araçları

| Araç | Kullanım yüzdesi | Ne için |
|------|------------------|---------|
| Claude Code | %{{___}} | Kod üretme, refactoring, Clean Arch kontrolü |
| ChatGPT | %{{___}} | Dokümantasyon yazımı |
| Cursor / Copilot | %{{___}} | Autocomplete |
| v0 / Galileo / Uizard | %{{___}} | UI tasarım ilham |

### 13.7 İletişim

- Öğrenci No: {{ÖĞRENCİ NO}}
- E-posta: {{E-POSTA}}
- GitHub: [*…*]
- LinkedIn (opsiyonel): [*…*]

---

## Ekler

- [ ] Mimari karar kayıtları (ADR) — `repo/docs/adr/`
- [ ] 8+ ekran görüntüsü (splash, onboarding, login, home empty/full, detail, settings, error, dark mode)
- [ ] Mimari diyagramlar (C4 Context, Container, Sequence, ERD, user flow)
- [ ] Wireframe + mockup (Figma linki dahil)
- [ ] OpenAPI spec (`repo/openapi.yaml`) — backend varsa
- [ ] Rakip analizi ekran görüntüleri
- [ ] Demo video (`demo.mp4` veya `demo.gif`) — 30-60 sn ana akış
- [ ] Maestro flow YAML'ları (`repo/test/flows/`)
- [ ] Release APK — `repo/release/app-release.apk`
- [ ] `LICENSE` — MIT
- [ ] `.env.example` — ortam değişkenleri şablonu
- [ ] `pubspec.lock` commit edilmiş

> **Not:** Yukarıdaki tüm ekler, `repo/` klasörünüzde kendi tercih ettiğiniz yapıda tutulabilir. Belirli bir alt klasör dayatması yoktur. Rapor içerisinde bu dosyalara referans veriniz.

---

<sub>Bu rapor `BMU1422 Mobil Programlama` dersi kapsamında, `mobile/Final-Proje/_SABLON/PROJE-RAPORU.md` şablonu kullanılarak hazırlanmıştır.</sub>
