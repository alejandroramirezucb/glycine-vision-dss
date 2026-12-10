from typing import Annotated

from fastapi import FastAPI, File, Form, HTTPException, Request, UploadFile
from fastapi.middleware.cors import CORSMiddleware

from config import CORS_ORIGINS, MAX_UPLOAD_BYTES
from inference.diagnosis import DiagnosisService
from inference.image_io import decode_image

_LOCAL_ORIGINS = r"https?://(localhost|127\.0\.0\.1)(:\d+)?"
_SECURITY_HEADERS = {
    "X-Content-Type-Options": "nosniff",
    "Cache-Control": "no-store",
    "X-Frame-Options": "DENY",
    "Referrer-Policy": "no-referrer",
}

Latitude = Annotated[float | None, Form(ge=-90, le=90)]
Longitude = Annotated[float | None, Form(ge=-180, le=180)]


def create_app(
    service: DiagnosisService,
    max_upload_bytes: int = MAX_UPLOAD_BYTES,
    cors_origins: list[str] = CORS_ORIGINS,
) -> FastAPI:
    app = FastAPI(title="Glycine Vision Inference API")
    app.add_middleware(
        CORSMiddleware,
        allow_origins=cors_origins,
        allow_origin_regex=None if cors_origins else _LOCAL_ORIGINS,
        allow_methods=["POST"],
        allow_headers=["*"],
    )

    @app.middleware("http")
    async def security_headers(request: Request, call_next):
        response = await call_next(request)
        response.headers.update(_SECURITY_HEADERS)
        return response

    @app.post("/api/diagnose")
    async def diagnose(image: Annotated[UploadFile, File()], lat: Latitude = None, lon: Longitude = None):
        payload = await image.read(max_upload_bytes + 1)
        if len(payload) > max_upload_bytes:
            raise HTTPException(status_code=413, detail="Image too large")
        image_bgr = decode_image(payload)
        if image_bgr is None:
            raise HTTPException(status_code=415, detail="Unsupported media type")
        coarse_lat = round(lat, 2) if lat is not None else None
        coarse_lon = round(lon, 2) if lon is not None else None
        try:
            return service.diagnose(image_bgr, coarse_lat, coarse_lon)
        except Exception as error:
            raise HTTPException(status_code=500, detail="Diagnosis failed") from error

    return app
