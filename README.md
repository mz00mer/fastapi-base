# fastapi-base

Shared base Docker image for every Python app in the mz00mer portfolio.

## Usage

In an app's Dockerfile:

```dockerfile
FROM ghcr.io/mz00mer/fastapi-base:3.11-2026.10

USER root
RUN apt-get update && apt-get install -y --no-install-recommends nodejs npm \
    && rm -rf /var/lib/apt/lists/*
USER appuser

WORKDIR /app
COPY --chown=appuser:app pyproject.toml ./
RUN pip install --no-cache-dir .
COPY --chown=appuser:app . .

RUN npx --yes tailwindcss@3.4 -i src/<app>/static/css/input.css \
  -o src/<app>/static/css/app.css --minify
USER root
RUN apt-get -y purge nodejs npm && apt-get -y autoremove
USER appuser

CMD ["gunicorn", "<app>.main:app", "-k", "uvicorn.workers.UvicornWorker", \
     "-w", "2", "-b", "0.0.0.0:8000"]
```

## What's in this image

- Python 3.11 (slim), Debian packages upgraded at build time
- tini (PID 1 signal handler)
- WeasyPrint runtime deps (cairo, pango, DejaVu/Liberation fonts)
- tesseract-ocr
- libpq5
- Non-root `appuser` user
- Default healthcheck on `/health`

## Versioning

Tags follow the pattern `<python-version>-<release-yyyy.mm>`:
- `3.11-2026.10` — Python 3.11, Oct 2026: Debian security upgrades + pip/setuptools/wheel bumped (clears trivy HIGH/CRITICAL).
- `3.11-2026.05` — Python 3.11, May 2026 release.

Apps pin a specific tag in their Dockerfile. Bumping the tag is a portfolio-
wide change and should be coordinated.

## Updating

To publish a new version:
1. Edit Dockerfile (e.g., bump a system dep or Python patch version).
2. Update the tag list in `.github/workflows/publish.yml`.
3. Commit and push to `main`.
4. Workflow publishes to ghcr.io within ~5 minutes.

Apps consuming the image must bump their `FROM` line in their own Dockerfile
to pick up the new image.
