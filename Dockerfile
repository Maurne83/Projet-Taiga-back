# BUILD STAGE
FROM python:3.11-slim as builder

WORKDIR /taiga-back

RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
    gettext \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

# PRODUCTION STAGE
FROM python:3.11-slim

WORKDIR /taiga-back

RUN apt-get update && apt-get install -y \
    libpq5 \
    gettext \
    gosu \
    && rm -rf /var/lib/apt/lists/*

RUN groupadd -r taiga && useradd -r -g taiga taiga

COPY --from=builder /root/.local /root/.local
COPY . .

# Copier la config Docker dans les settings
COPY docker/config.py settings/config.py

ENV PATH=/root/.local/bin:$PATH
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV DJANGO_SETTINGS_MODULE=settings.config

RUN chmod +x docker/entrypoint.sh
RUN chmod +x docker/async_entrypoint.sh

EXPOSE 8000

ENTRYPOINT ["docker/entrypoint.sh"]