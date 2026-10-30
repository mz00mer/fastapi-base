FROM python:3.11-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# System deps shared by all apps in the portfolio:
# - tini: PID 1 signal handler
# - WeasyPrint runtime: cairo, pango, fonts
# - tesseract: OCR (used by BixiMenus)
# - libpq5: Postgres client lib (asyncpg fast path; psycopg)
# - ca-certificates + curl: HTTPS + healthchecks
# apt-get upgrade pulls Debian security fixes newer than the python:3.11-slim
# tag; rebuild monthly (new tag) so fixable CVEs don't pile up in apps' trivy gate.
RUN apt-get update && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
        tini \
        libcairo2 libpango-1.0-0 libpangoft2-1.0-0 \
        fonts-dejavu fonts-liberation \
        tesseract-ocr \
        libpq5 \
        ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

# The slim image's bundled pip/setuptools/wheel carry fixable CVEs (setuptools
# also vendors old wheel + jaraco.context) — upgrade them in the base layer.
RUN pip install --no-cache-dir --upgrade pip setuptools wheel

# Non-root app user
RUN groupadd --system app && useradd --system --gid app --create-home --home-dir /app appuser
WORKDIR /app

# Default healthcheck — apps may override
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD curl -fsS http://localhost:8000/health || exit 1

USER appuser
ENTRYPOINT ["/usr/bin/tini", "--"]

# Default CMD — every app overrides with its own module:
# CMD ["gunicorn", "<app>.main:app", "-k", "uvicorn.workers.UvicornWorker", "-w", "2", "-b", "0.0.0.0:8000"]
CMD ["python", "-c", "print('Override CMD in app Dockerfile')"]
