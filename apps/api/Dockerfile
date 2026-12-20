# syntax=docker/dockerfile:1.7
# Engineering Co-Pilot · backend image (API and Celery workers share it; the command differs)

FROM python:3.12-slim-bookworm AS base
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy
RUN apt-get update \
 && apt-get install -y --no-install-recommends pandoc git ca-certificates libmagic1 \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app

FROM base AS deps
# Some locked dependencies are built from source on Linux ARM64.
RUN apt-get update \
 && apt-get install -y --no-install-recommends build-essential cmake pkg-config \
 && rm -rf /var/lib/apt/lists/*
COPY --from=ghcr.io/astral-sh/uv:0.9 /uv /usr/local/bin/uv
COPY requirements.lock ./
RUN uv pip install --system --no-deps -r requirements.lock

FROM base AS backend
# Remove the base image's pip before copying the locked Python environment.
RUN python -m pip uninstall --yes pip
RUN groupadd --system --gid 10001 copilot && useradd --system --uid 10001 --gid copilot --home /app copilot
COPY --from=deps /usr/local/lib/python3.12/site-packages /usr/local/lib/python3.12/site-packages
COPY --from=deps /usr/local/bin /usr/local/bin
COPY --chown=copilot:copilot app ./app
COPY --chown=copilot:copilot packages ./packages
# The migration files are added by the database baseline task.
RUN --mount=type=bind,source=.,target=/src \
    if [ -d /src/migrations ]; then cp -R /src/migrations ./; fi \
 && if [ -f /src/alembic.ini ]; then cp /src/alembic.ini ./; fi
USER 10001:10001
EXPOSE 8000

FROM backend AS dev
# Compose bind-mounts the source and enables reload.
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]

FROM backend AS runtime
# pip vendors setuptools; dependency installation is complete in the build stage.
USER root
RUN python -m pip uninstall --yes pip
USER 10001:10001
HEALTHCHECK --interval=30s --timeout=3s --start-period=20s --retries=3 \
  CMD ["python", "-c", "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/healthz', timeout=2).status == 200 else 1)"]
# API (default). Workers override the command, e.g.:
#   celery -A app.worker.celery_app worker -Q generate,artifacts --concurrency 4
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--proxy-headers", "--workers", "2"]
