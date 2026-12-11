FROM python:3.10.20-slim-bookworm

ENV PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONUNBUFFERED=1 \
    PYTORCH_ENABLE_MPS_FALLBACK=1 \
    PORT=8080 \
    HOSTNAME=0.0.0.0

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates \
      ffmpeg \
      libfontconfig1 \
      libgl1 \
      libglib2.0-0 \
      libgomp1 \
      libsm6 \
      libxext6 \
      libxrender1 \
    && rm -rf /var/lib/apt/lists/*

RUN python -m pip install --no-cache-dir --upgrade pip && \
    python -m pip install --no-cache-dir \
      torch==2.12.0+cpu torchvision==0.27.0+cpu \
      --index-url https://download.pytorch.org/whl/cpu

COPY requirements-lock.txt /tmp/requirements-lock.txt
RUN python -m pip install --no-cache-dir -r /tmp/requirements-lock.txt && \
    python -m pip install --no-cache-dir \
      numpy==1.26.4 opencv-python-headless==4.10.0.84 \
      rembg==2.0.59 onnxruntime==1.20.1 && \
    python -c 'import rembg, onnxruntime; print("RemoveBG dependencies ready")'

COPY IOPaint-1.5.3-py3-none-any.whl /tmp/IOPaint-1.5.3-py3-none-any.whl
RUN echo "ebb158ffa916b1b708ab1edf7fb675ef1ccec055ff980c4212cd66ca8699f172  /tmp/IOPaint-1.5.3-py3-none-any.whl" | sha256sum -c - && \
    python -m pip install --no-cache-dir --no-deps /tmp/IOPaint-1.5.3-py3-none-any.whl && \
    rm -f /tmp/IOPaint-1.5.3-py3-none-any.whl /tmp/requirements-lock.txt && \
    python -c 'import importlib.metadata; assert importlib.metadata.version("IOPaint") == "1.5.3"'

ARG IMAGE_SOURCE
LABEL org.opencontainers.image.title="IOPaint" \
      org.opencontainers.image.description="IOPaint 1.5.3 CPU image with the Lazycat WebView state fix" \
      org.opencontainers.image.version="1.5.3" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.documentation="https://github.com/Sanster/IOPaint"

EXPOSE 8080
CMD ["iopaint", "start", "--model=lama", "--device=cpu", "--host=0.0.0.0", "--port=8080", "--model-dir=/lzcapp/var/models"]
