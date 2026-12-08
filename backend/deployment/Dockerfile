# syntax=docker/dockerfile:1
# ^ This directive enables modern BuildKit features.
# Points to the latest stable release of version 1 syntax features.
# It allows us to use 'RUN --mount' for cleaner requirements installation and to use 'COPY --exclude'

# ===========================================================
# STAGE 1: Builder
# This stage is responsible for compiling dependencies.
# ===========================================================
FROM python:3.15.2-slim-trixie AS builder

# Environment Variables for Builder
# - PYTHONDONTWRITEBYTECODE=1 : Prevents .pyc files.
# - PYTHONUNBUFFERED=1 : Flushes logs to terminal immediately.
# - PIP_NO_CACHE_DIR=1 : Disables pip cache to reduce the image size and prevent caching issues.
# - PIP_DISABLE_PIP_VERSION_CHECK=1 : Suppresses the "new version available" warning to keep build logs clean.
# - We intentionally don't write PYTHON_GIL and PYTHON_JIT in order to use Python's stable defaults (GIL enabled, JIT disabled).
#   These features are experimental in Python 3.14 and may introduce instability or unpredictable CPU usage in production.
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# System Dependencies for Building
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/src/app

# Requirements Installation (Wheel Creation)
ARG REQUIREMENTS_FILE_NAME

# There is no need to "--no-cache-dir" from the command below because ENV handles it.
RUN --mount=type=bind,source=requirements,target=/tmp/requirements \
    pip install --upgrade pip && \
    pip wheel --wheel-dir /usr/src/app/wheels \
    -r /tmp/requirements/${REQUIREMENTS_FILE_NAME}


# ===========================================================
# STAGE 2: Final Production Image
# This is the actual image that will run in Production.
# ===========================================================
FROM python:3.15.2-slim-trixie

# Environment Variables
# - PYTHONDONTWRITEBYTECODE=1 : Prevents .pyc files.
# - PYTHONUNBUFFERED=1 : Flushes logs to terminal immediately.
# - PIP_NO_CACHE_DIR=1 : Disables pip cache to reduce the image size and prevent caching issues.
# - PIP_DISABLE_PIP_VERSION_CHECK=1 : Suppresses the "new version available" warning to keep build logs clean.
# - PSYCOPG_IMPL to make sure that , PostgreSQL uses c
# - We intentionally don't write PYTHON_GIL and PYTHON_JIT in order to use Python's stable defaults (GIL enabled, JIT disabled).
#   These features are experimental in Python 3.14 and may introduce instability or unpredictable CPU usage in production. 
# - LANG/LC_ALL: Sets system language to English (UTF-8) for logs/errors stability.
# - PYTHONFAULTHANDLER=1 : Force tracebacks on segfaults (Useful for debugging crashes in C extensions like Pillow)
# - MALLOC_ARENA_MAX=2 : Memory Management: Prevent memory fragmentation in Glibc (Crucial for Gunicorn)
# - Thread Limiting: Prevent libraries from launching too many threads per Gunicorn worker
#     OMP_NUM_THREADS=1
#     MKL_NUM_THREADS=1
#     OPENBLAS_NUM_THREADS=1
#     NUMEXPR_NUM_THREADS=1
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PSYCOPG_IMPL=c \
    LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8 \
    PYTHONFAULTHANDLER=1 \
    MALLOC_ARENA_MAX=2 \
    OMP_NUM_THREADS=1 \
    MKL_NUM_THREADS=1 \
    OPENBLAS_NUM_THREADS=1 \
    NUMEXPR_NUM_THREADS=1
    #ENTRYPOINT_PATH="/usr/local/bin/entrypoint.sh"

# System Dependencies
# We install ONLY runtime essential tools:
# - locales: Required to generate languages (EN, IT, ES, FR, DE).
# - netcat-openbsd: Used in entrypoint to wait for DB.
# - libpq5: Required for PostgreSQL client.
# - Note on Locales: We explicitly uncomment en_US, it_IT, es_ES, fr_FR, de_DE
#   so Python can handle dates/numbers in these formats if needed.
# - Image Format Runtimes (Libraries needed to RUN Pillow)
#   libfribidi0 ( for writing RTL in image)
RUN apt-get update && apt-get install -y --no-install-recommends \
    locales \
    gettext \
    netcat-openbsd \
    libpq5 \
    libfribidi0 \
    && sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen \
    && sed -i '/fr_FR.UTF-8/s/^# //g' /etc/locale.gen \
    && locale-gen \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Requirements Installation
COPY --from=builder /usr/src/app/wheels /wheels

# There is no need to "--no-cache-dir" from the command below because ENV handles it.
RUN pip install --upgrade pip && \
    pip install /wheels/* && \
    rm -rf /wheels

# Entrypoint Configuration

# ARG ENTRYPOINT_FILE


# # The Specific Setup
# # We copy entrypoint to /usr/local/bin for global access and standard naming.
# COPY ${ENTRYPOINT_FILE} ${ENTRYPOINT_PATH}

# RUN chmod +x ${ENTRYPOINT_PATH}

# The Bulk Copy (With Exclude!)
# We copy everything BUT exclude the 'requirements' directory
# because we don't need raw requirement text files in final image.
COPY --exclude=requirements --exclude=deployment . .

# Build-time: ensure logs dir exists so Django LOGGING works during compilemessages
# RUN mkdir -p /app/logs && \
#     python manage.py compilemessages --verbosity=3 \
#     && apt-get remove -y gettext \
#     && apt-get autoremove -y

# Document the port
EXPOSE 8000

# "/usr/local/bin/entrypoint.sh" must be hardcoded here so Linux signals work properly
# ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]

# CMD ["web"]