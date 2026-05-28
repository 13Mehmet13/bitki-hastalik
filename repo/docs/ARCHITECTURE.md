# ARCHITECTURE

## Genel Yapi

Sistem iki ana bolumden olusur:
1. Flutter mobil istemci (`repo/`)
2. FastAPI + PyTorch backend (`backend/`)

## Mobil Akis

1. Kullanici fotograf secer (kamera/galeri)
2. Uygulama gorseli backend `/predict` endpointine gonderir
3. Sonuc ekranda Turkce etiket + guven degeri ile gosterilir
4. Kullanici alarm olusturur ve takip eder

## Katmanlar

- Presentation: ekranlar ve UI
- Service: auth, prediction, alarm servisleri
- Data: API cagrilari, local storage
