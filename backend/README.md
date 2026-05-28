# PlantCare Pro - Backend

Bu klasor, model servisleme backend dosyalarini icerir.

## Icerik

- `backend_real.py`: FastAPI uygulamasi
- `model.pth`: mobilin kullandigi model agirliklari
- `egitim.py`: egitim scripti
- `plantvillage_250/`: veri seti klasoru
- `results_mobilenetv2_250/`: egitim cikti grafikleri

## Kurulum

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Calistirma

```bash
uvicorn backend_real:app --host 127.0.0.1 --port 8000
```

## Endpointler

### `GET /health`
Servis durumu ve sinif sayisini dondurur.

### `POST /predict`
`multipart/form-data` ile `file` alir ve `top1` + `top5` tahmin dondurur.

## Hızlı Test

```bash
curl http://127.0.0.1:8000/health
```
