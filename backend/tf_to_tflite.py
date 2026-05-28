import torch
import tensorflow as tf
import numpy as np
from torchvision import models

# =============================
# AYARLAR
# =============================
NUM_CLASSES = 38
INPUT_SIZE = 224
PTH_PATH = "modelplantvillage_mobilenetv2_250.pth"
TFLITE_PATH = "plantvillage.tflite"

# =============================
# 1️⃣ PyTorch modelini yükle
# =============================
model = models.mobilenet_v2(weights=None)
model.classifier[1] = torch.nn.Linear(
    model.classifier[1].in_features,
    NUM_CLASSES
)

state_dict = torch.load(PTH_PATH, map_location="cpu")
model.load_state_dict(state_dict)
model.eval()

# =============================
# 2️⃣ TorchScript'e çevir
# =============================
dummy_input = torch.randn(1, 3, INPUT_SIZE, INPUT_SIZE)
traced = torch.jit.trace(model, dummy_input)
traced.save("model.pt")

# =============================
# 3️⃣ TorchScript → TensorFlow
# =============================
# PyTorch → NumPy forward wrapper
class TorchWrapper(tf.Module):
    def __init__(self, torch_model):
        super().__init__()
        self.model = torch_model

    @tf.function(
        input_signature=[tf.TensorSpec([None, 3, INPUT_SIZE, INPUT_SIZE], tf.float32)]
    )
    def __call__(self, x):
        x = torch.from_numpy(x.numpy())
        y = self.model(x)
        return tf.convert_to_tensor(y.detach().numpy())

wrapper = TorchWrapper(traced)

# =============================
# 4️⃣ SavedModel olarak kaydet
# =============================
tf.saved_model.save(wrapper, "tf_model")

# =============================
# 5️⃣ TFLite'a çevir
# =============================
converter = tf.lite.TFLiteConverter.from_saved_model("tf_model")
converter.optimizations = [tf.lite.Optimize.DEFAULT]
tflite_model = converter.convert()

with open(TFLITE_PATH, "wb") as f:
    f.write(tflite_model)

print("✅ PTH → TFLite dönüşümü tamamlandı")
