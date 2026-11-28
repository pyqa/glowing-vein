# syntax=docker/dockerfile:1
#
# glowing-vein: a small, ready-to-run image for Python + Selenium browser tests.
#
#   docker build -t glowing-vein .
#   docker run --rm --shm-size=1g -v "$PWD:/tests" glowing-vein
#
# Chromium and its matching chromedriver come from the Debian archive, so the
# two always share a version, work on amd64 and arm64, and get Debian security
# updates on every rebuild. No third-party apt repo or driver download is needed.

ARG PYTHON_VERSION=3.14
FROM python:${PYTHON_VERSION}-slim-trixie

# Set WITH_JAVA=true to add a headless Java runtime (for Selenium Grid, Allure, etc.).
ARG WITH_JAVA=false

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    # Point Selenium straight at the packaged driver, so it skips the Selenium
    # Manager lookup and needs no network access at test time.
    SE_CHROMEDRIVER=/usr/bin/chromedriver

# One layer for system packages; the apt cache lives in a BuildKit cache mount,
# so it speeds up rebuilds without ending up in the image.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    set -eux; \
    rm -f /etc/apt/apt.conf.d/docker-clean; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        chromium \
        chromium-driver \
        fonts-liberation \
        tzdata; \
    if [ "$WITH_JAVA" = "true" ]; then \
        apt-get install -y --no-install-recommends default-jre-headless; \
    fi; \
    chromium --version; \
    chromedriver --version

COPY requirements.txt /tmp/requirements.txt
RUN pip install --requirement /tmp/requirements.txt && rm /tmp/requirements.txt

# Run tests as an unprivileged user.
RUN useradd --create-home --uid 1000 --shell /bin/bash tester
USER 1000:1000
WORKDIR /tests

CMD ["pytest"]
