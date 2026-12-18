
# ================================
# Stage 1 : Build
# ================================
FROM python:3.12-slim AS build

RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Mettre à jour pip
RUN python -m pip install --no-cache-dir --upgrade pip setuptools>=78.1.1

# Copier uniquement les dépendances
COPY requirements.txt .

# Installer les dépendances dans /install
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt


# ================================
# Stage 2 : Runtime
# ================================
FROM python:3.12-slim

RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*



WORKDIR /app

# Version de l'application
ARG APP_VERSION=1.0.0
ENV APP_VERSION=${APP_VERSION}

# Copier les dépendances depuis le stage build
COPY --from=build /install /usr/local

# Mettre à jour pip dans l'image finale
RUN python -m pip install --no-cache-dir --upgrade pip setuptools>=78.1.1

# Copier le code source après les dépendances
COPY . .

# Configuration SQLite
ENV VINCITASKS_DB=/tmp/vincitasks.db

# Créer un utilisateur non-root (UID 10001)
RUN useradd --uid 10001 --no-create-home --shell /usr/sbin/nologin appuser

USER 10001

EXPOSE 8000

# Healthcheck
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=3)" || exit 1

# Démarrage Gunicorn
CMD ["gunicorn", "-b", "0.0.0.0:8000", "wsgi:app"]
