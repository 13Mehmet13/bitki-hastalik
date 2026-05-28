import onnx
from onnx_tf.backend import prepare

onnx_model_path = "plantvillage.onnx"
tf_model_path = "tf_model"

onnx_model = onnx.load(onnx_model_path)
tf_rep = prepare(onnx_model)
tf_rep.export_graph(tf_model_path)

print("✅ ONNX → TensorFlow SavedModel tamamlandı")
