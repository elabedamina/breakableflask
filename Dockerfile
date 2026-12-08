# --- Étape 1 : build (les outils de compilation restent ici) ---
FROM python:3.11-slim AS builder
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends gcc libpq-dev \
    && rm -rf /var/lib/apt/lists/*
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
    && pip uninstall -y setuptools wheel

# --- Étape 2 : image finale, légère et sans root ---
FROM python:3.11-slim
RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends libpq5 \
    && rm -rf /var/lib/apt/lists/* \
    && pip uninstall -y setuptools wheel \
    && useradd -m appuser
WORKDIR /app
COPY --from=builder /opt/venv /opt/venv
COPY --chown=appuser:appuser . /app
ENV PATH="/opt/venv/bin:$PATH"
USER appuser
EXPOSE 4000
CMD ["python", "main.py"]
