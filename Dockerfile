
# Stage 1: Build dependencies
FROM python:3.11-slim AS builder

WORKDIR /app

RUN python -m venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

# Upgrade vulnerable Python packaging components
RUN python -m pip install --no-cache-dir --upgrade \
    "setuptools==84.2.1" \
    "wheel>=0.46.2" \
    "jaraco.context>=6.1.0"


# Stage 2: Production image
FROM python:3.11-slim

WORKDIR /app

# Update OS packages and global setuptools
RUN apt-get update && apt-get upgrade -y \
    && python -m pip install --no-cache-dir --upgrade "setuptools==84.2.1" \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copy virtual environment
COPY --from=builder /opt/venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"

# Create non-root user
RUN useradd --create-home appuser

COPY --chown=appuser:appuser . .

USER appuser

EXPOSE 8000

# Container health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
 CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health')"

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
