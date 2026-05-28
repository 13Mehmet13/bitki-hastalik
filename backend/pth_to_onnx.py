import torch
from torchvision import models

NUM_CLASSES = 38  # senin sınıf sayın

model = models.mobilenet_v2(weights=None)
model.classifier[1] = torch.nn.Linear(
    model.classifier[1].in_features,
    NUM_CLASSES
)

state_dict = torch.load(
    "results_mobilenetv2_250/plantvillage_mobilenetv2_250.pth",
    map_location="cpu"
)
model.load_state_dict(state_dict)
model.eval()

dummy_input = torch.randn(1, 3, 224, 224)

torch.onnx.export(
    model,
    dummy_input,
    "plantvillage.onnx",
    input_names=["input"],
    output_names=["output"],
    opset_version=11
)

print("✅ ONNX model oluşturuldu")
