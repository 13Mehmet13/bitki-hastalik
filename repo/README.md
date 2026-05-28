# PlantCare Pro - Flutter Kaynak Kodu

Bu klasor, projenin mobil uygulama kodunu icerir.

## Proje Ozeti

PlantCare Pro, bitki fotografi uzerinden hastalik/tur tahmini yapan ve kullaniciya Turkce bakim onerisi ile alarm takibi sunan bir mobil uygulamadir.

Ana akis:
1. Kullanici giris yapar.
2. Kamera veya galeriden fotograf secer.
3. Gorsel backend `/predict` endpointine gonderilir.
4. En guclu tahmin ve guven yuzdesi sonuc ekranda gosterilir.
5. Kullanici bakim alarmini olusturur ve takip eder.

## Klasor Icerigi

- `lib/`: ekranlar, servisler, modeller
- `assets/`: alarm sesleri ve statik dosyalar
- `android/`, `ios/`, `macos/`: platform dosyalari
- `test/`: birim/widget testleri
- `docs/`: mimari ve teknik dokumanlar

## Calistirma

```bash
flutter pub get
flutter run -d <device_id>
```

Backend ayri klasorde calisir:
`../backend`

## API Baglantisi

Varsayilan backend adresi:
- iOS: `http://127.0.0.1:8000`
- Android emulator: `http://10.0.2.2:8000`

Gerekirse:

```bash
flutter run --dart-define=API_BASE_URL=http://<ip>:8000
```

## Notlar

- Bu repo teslim surumudur.
- Build, cache ve gizli anahtar dosyalari repoya dahil edilmemistir.
