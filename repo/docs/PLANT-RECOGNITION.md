# PLANT RECOGNITION

## Model

- Framework: PyTorch
- Ag: MobileNetV2
- Model dosyasi: `backend/model.pth`

## Veri Seti

- Klasor: `backend/plantvillage_250`
- Sinif sayisi: 38
- Toplam gorsel: 9401

## API Sonucu

`/predict` endpointi:
- `top1`: en guclu tahmin
- `top5`: ilk 5 aday

Mobil uygulama bu sonuclari Turkce etikete cevirip kullaniciya sunar.
