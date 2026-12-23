
import json
from pathlib import Path
import io

import numpy as np
import onnxruntime as ort
from PIL import Image, ImageOps

BASE_DIR = Path(__file__).resolve().parent
MODEL_PATH = BASE_DIR / "models" / "plant_disease_model.onnx"
CONFIG_PATH = BASE_DIR / "models" / "config.json"

# Provisional screening thresholds only.
# These are NOT calibrated or validated diagnostic guarantees.
MIN_CONFIDENCE = 0.70
MIN_MARGIN = 0.15

MODEL_NAME = "PlantVillage MobileNetV2"
MODEL_CLASS_COUNT = 38

MODEL_NOTICE = (
    "This AI model was trained on PlantVillage images and can only classify "
    "among its 38 trained categories. It may misclassify unfamiliar diseases, "
    "real-world farm photographs, or unsupported conditions. A high confidence "
    "score does not prove that a prediction is correct."
)


class PlantDiseaseModel:
    def __init__(self):
        if not MODEL_PATH.exists():
            raise FileNotFoundError(
                f"ONNX model not found: {MODEL_PATH}"
            )

        if not CONFIG_PATH.exists():
            raise FileNotFoundError(
                f"Model configuration not found: {CONFIG_PATH}"
            )

        self.session = ort.InferenceSession(
            str(MODEL_PATH),
            providers=["CPUExecutionProvider"],
        )

        with open(CONFIG_PATH, "r", encoding="utf-8") as file:
            config = json.load(file)

        self.labels = {
            int(key): value
            for key, value in config["id2label"].items()
        }

        self.input_name = self.session.get_inputs()[0].name

        if len(self.labels) != MODEL_CLASS_COUNT:
            raise ValueError(
                f"Expected {MODEL_CLASS_COUNT} model labels, "
                f"but found {len(self.labels)}."
            )

    def preprocess(self, image_bytes):
        image = Image.open(io.BytesIO(image_bytes))
        image = ImageOps.exif_transpose(image).convert("RGB")

        width, height = image.size

        if width < 100 or height < 100:
            raise ValueError(
                "Image resolution is too small. Please upload a clearer image."
            )

        if width * height > 25_000_000:
            raise ValueError(
                "Image resolution is too large. Please upload a smaller image."
            )

        # Resize shortest edge to 256 pixels.
        scale = 256 / min(width, height)
        new_width = round(width * scale)
        new_height = round(height * scale)

        image = image.resize(
            (new_width, new_height),
            Image.Resampling.BILINEAR,
        )

        # Center crop to 224 x 224.
        left = (new_width - 224) // 2
        top = (new_height - 224) // 2

        image = image.crop(
            (left, top, left + 224, top + 224)
        )

        array = np.asarray(image, dtype=np.float32) / 255.0
        array = (array - 0.5) / 0.5
        array = np.transpose(array, (2, 0, 1))
        array = np.expand_dims(array, axis=0)

        return array.astype(np.float32)

    def predict(self, image_bytes):
        input_tensor = self.preprocess(image_bytes)

        outputs = self.session.run(
            None,
            {self.input_name: input_tensor},
        )

        logits = outputs[0][0].astype(np.float64)

        # Stable softmax conversion.
        logits -= np.max(logits)
        probabilities = np.exp(logits)
        probabilities /= np.sum(probabilities)

        order = np.argsort(probabilities)[::-1]

        first_index = int(order[0])
        second_index = int(order[1])

        confidence = float(probabilities[first_index])
        second_confidence = float(probabilities[second_index])
        margin = confidence - second_confidence

        top_predictions = []

        for index in order[:3]:
            index = int(index)
            top_predictions.append({
                "label": self.labels[index],
                "confidence": round(
                    float(probabilities[index]) * 100,
                    2,
                ),
            })

        is_confident_enough = (
            confidence >= MIN_CONFIDENCE
            and margin >= MIN_MARGIN
        )

        result = {
            "prediction": self.labels[first_index],
            "confidence": round(confidence * 100, 2),
            "second_prediction": self.labels[second_index],
            "second_confidence": round(
                second_confidence * 100,
                2,
            ),
            "top_predictions": top_predictions,
            "model_name": MODEL_NAME,
            "model_class_count": MODEL_CLASS_COUNT,
            "model_notice": MODEL_NOTICE,
            "threshold_notice": (
                "The confidence and prediction-margin thresholds are "
                "provisional screening settings, not validated guarantees."
            ),
        }

        if not is_confident_enough:
            return {
                "status": "low_confidence",
                "message": (
                    "The model could not produce a sufficiently clear "
                    "screening result. The displayed classes are only the "
                    "closest matches among the model's trained categories. "
                    "Do not use them as a diagnosis. Try a clearer photograph "
                    "or consult an agricultural expert."
                ),
                **result,
            }

        return {
            "status": "prediction_available",
            "message": (
                "The model produced a screening suggestion. This is not a "
                "confirmed diagnosis. Verify the result with an agricultural "
                "expert before taking action."
            ),
            **result,
        }


plant_disease_model = PlantDiseaseModel()
