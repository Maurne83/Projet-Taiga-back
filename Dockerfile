# BUILD STAGE
FROM python:3.11-slim as builder

WORKDIR /taiga-back

# Dépendances système
RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
    gettext \
    && rm -rf /var/lib/apt/lists/*

# Dépendances Python
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

# PRODUCTION STAGE
FROM python:3.11-slim

WORKDIR /taiga-back

# Dépendances système runtime uniquement
RUN apt-get update && apt-get install -y \
    libpq5 \
    gettext \
    && rm -rf /var/lib/apt/lists/*

# Copie des dépendances Python depuis le builder
COPY --from=builder /root/.local /root/.local

# Copie du code source
COPY . .

# Variables d'environnement
ENV PATH=/root/.local/bin:$PATH
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Collecte des fichiers statiques
RUN python manage.py collectstatic --noinput || true

# Entrypoint officiel
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 8000

ENTRYPOINT ["/entrypoint.sh"]
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "4", "taiga.wsgi:application"]