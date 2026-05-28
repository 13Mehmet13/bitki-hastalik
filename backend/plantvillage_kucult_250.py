import os
import random
from PIL import Image

# ================== AYARLAR ==================
INPUT_DIR = r"C:\Users\Zeynebb\Desktop\plantvillage dataset\color"
OUTPUT_DIR = "plantvillage_250"
IMG_SIZE = (224, 224)
MAX_IMAGES_PER_CLASS = 250

# ================== KLASÖR ==================
os.makedirs(OUTPUT_DIR, exist_ok=True)

for cls in os.listdir(INPUT_DIR):
    cls_path = os.path.join(INPUT_DIR, cls)

    if not os.path.isdir(cls_path):
        continue

    print(f"İşleniyor: {cls}")

    out_cls_path = os.path.join(OUTPUT_DIR, cls)
    os.makedirs(out_cls_path, exist_ok=True)

    images = os.listdir(cls_path)
    random.shuffle(images)

    images = images[:MAX_IMAGES_PER_CLASS]

    for img_name in images:
        img_path = os.path.join(cls_path, img_name)

        try:
            img = Image.open(img_path).convert("RGB")
            img = img.resize(IMG_SIZE)
            img.save(os.path.join(out_cls_path, img_name))
        except Exception as e:
            print(f"Hata ({img_name}): {e}")

print("✅ Her sınıftan 250 görüntü ile küçültme tamamlandı")
