from api import create_app
from config import DISEASE_CONFIDENCE, HEALTH_GATE, MAX_IMAGE_SIDE
from inference.diagnosis import DiagnosisService
from inference.leaf_analyzer import SeverityAnalyzer
from inference.model_registry import ModelRegistry
from inference.preprocessor import Preprocessor
from services.climate import fetch_climate

_registry = ModelRegistry()
app = create_app(
    DiagnosisService(
        segmenter=_registry.segmenter,
        health=_registry.health,
        disease=_registry.disease,
        severity=SeverityAnalyzer(),
        preprocessor=Preprocessor(),
        climate_provider=fetch_climate,
        health_gate=HEALTH_GATE,
        disease_confidence=DISEASE_CONFIDENCE,
        max_image_side=MAX_IMAGE_SIDE,
    )
)

print("[ok] Health model:", _registry.health.labels)
print("[ok] Disease model:", _registry.disease.labels)
print(f"[ok] Segmenter: {'loaded' if _registry.segmenter else 'not available'}")


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host="0.0.0.0", port=8001)
