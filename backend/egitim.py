import torch
from torchvision import datasets, transforms, models
from torch.utils.data import DataLoader, random_split
import matplotlib.pyplot as plt
from sklearn.metrics import confusion_matrix, ConfusionMatrixDisplay
import os

# ================== AYARLAR ==================
DATA_DIR = "plantvillage_250"
RESULTS_DIR = "results_mobilenetv2_250"
os.makedirs(RESULTS_DIR, exist_ok=True)

device = "cuda" if torch.cuda.is_available() else "cpu"
print("Kullanılan cihaz:", device)

# ================== TRANSFORM ==================
transform = transforms.Compose([
    transforms.ToTensor(),
    transforms.Normalize(
        mean=[0.485, 0.456, 0.406],
        std=[0.229, 0.224, 0.225]
    )
])

# ================== DATASET ==================
dataset = datasets.ImageFolder(DATA_DIR, transform=transform)
num_classes = len(dataset.classes)

print("Toplam görüntü:", len(dataset))
print("Sınıf sayısı:", num_classes)

# ================== SPLIT ==================
train_size = int(0.8 * len(dataset))
val_size = len(dataset) - train_size
train_ds, val_ds = random_split(dataset, [train_size, val_size])

train_loader = DataLoader(
    train_ds,
    batch_size=4,      # 🔥 küçültüldü
    shuffle=True,
    num_workers=0      # 🔥 Windows için şart
)

val_loader = DataLoader(
    val_ds,
    batch_size=1,
    shuffle=False,
    num_workers=0
)

# ================== MODEL ==================
model = models.mobilenet_v2(pretrained=True)
model.classifier[1] = torch.nn.Linear(
    model.classifier[1].in_features,
    num_classes
)
model = model.to(device)

criterion = torch.nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.0001)

# ================== EĞİTİM ==================
epochs = 2   # 🔥 ilk deneme için
train_accs, val_accs = [], []
train_losses, val_losses = [], []

for epoch in range(epochs):
    print(f"\nEpoch {epoch+1} başladı")

    # -------- TRAIN --------
    model.train()
    correct, total, running_loss = 0, 0, 0

    for images, labels in train_loader:
        images, labels = images.to(device), labels.to(device)

        outputs = model(images)
        loss = criterion(outputs, labels)

        optimizer.zero_grad()
        loss.backward()
        optimizer.step()

        running_loss += loss.item()
        _, preds = torch.max(outputs, 1)
        correct += (preds == labels).sum().item()
        total += labels.size(0)

    train_acc = correct / total
    train_loss = running_loss / len(train_loader)

    # -------- VALIDATION --------
    model.eval()
    correct, total, running_loss = 0, 0, 0
    y_true, y_pred = [], []

    with torch.no_grad():
        for images, labels in val_loader:
            images, labels = images.to(device), labels.to(device)

            outputs = model(images)
            loss = criterion(outputs, labels)

            running_loss += loss.item()
            _, preds = torch.max(outputs, 1)

            y_true.extend(labels.cpu().numpy())
            y_pred.extend(preds.cpu().numpy())

            correct += (preds == labels).sum().item()
            total += labels.size(0)

    val_acc = correct / total
    val_loss = running_loss / len(val_loader)

    train_accs.append(train_acc)
    val_accs.append(val_acc)
    train_losses.append(train_loss)
    val_losses.append(val_loss)

    print(
        f"Epoch {epoch+1} | "
        f"Train Acc: {train_acc:.3f} | "
        f"Val Acc: {val_acc:.3f}"
    )

# ================== GRAFİKLER ==================
plt.figure()
plt.plot(train_accs, label="Train Accuracy")
plt.plot(val_accs, label="Validation Accuracy")
plt.legend()
plt.xlabel("Epoch")
plt.ylabel("Accuracy")
plt.title("Accuracy - MobileNetV2")
plt.savefig(f"{RESULTS_DIR}/accuracy.png")
plt.close()

plt.figure()
plt.plot(train_losses, label="Train Loss")
plt.plot(val_losses, label="Validation Loss")
plt.legend()
plt.xlabel("Epoch")
plt.ylabel("Loss")
plt.title("Loss - MobileNetV2")
plt.savefig(f"{RESULTS_DIR}/loss.png")
plt.close()

# ================== CONFUSION MATRIX ==================
cm = confusion_matrix(y_true, y_pred)
disp = ConfusionMatrixDisplay(
    confusion_matrix=cm,
    display_labels=dataset.classes
)

plt.figure(figsize=(12, 12))
disp.plot(xticks_rotation=90)
plt.title("Confusion Matrix - MobileNetV2")
plt.savefig(f"{RESULTS_DIR}/confusion_matrix.png")
plt.close()

# ================== MODEL ==================
torch.save(
    model.state_dict(),
    f"{RESULTS_DIR}/plantvillage_mobilenetv2_250.pth"
)

print("\n✅ Eğitim başarıyla tamamlandı")
