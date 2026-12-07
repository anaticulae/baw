# =============================================================================
# C O P Y R I G H T
# -----------------------------------------------------------------------------
# Copyright (c) 2022-2023 by Helmut Konrad Schewe. All rights reserved.
# This file is property of Helmut Konrad Schewe. Any unauthorized copy,
# use or distribution is an offensive act against international law and may
# be prosecuted under federal law. Its content is company confidential.
# =============================================================================


FROM python:3.13-slim

ARG VERSION=dev

LABEL org.opencontainers.image.title="baw" \
      org.opencontainers.image.description="Automate the boring stuff and speed up development." \
      org.opencontainers.image.authors="Helmut Konrad Schewe <helmutus@outlook.com>" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.licenses="MIT"

# ==================================================
# Build arguments
# ==================================================
ARG USERNAME=developer
ARG USER_UID=1000
ARG USER_GID=1000

# ==================================================
# Environment
# ==================================================
ENV BAW_HOME=/opt/baw \
    BAW_TMP=/var/tmp/baw \
    BAW_OUTPUT=/var/out \
    PYLINTHOME=/var/cache/pylint \
    VIRTUAL_ENV=/opt/venv \
    HOME=/home/developer \
    PATH="/opt/venv/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1

# ==================================================
# Shell
# ==================================================
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# ==================================================
# System dependencies
# ==================================================
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        bash \
        git \
        curl \
        ca-certificates \
        build-essential \
        pkg-config \
    && rm -rf /var/lib/apt/lists/*

# ==================================================
# Developer user
# ==================================================
RUN USER_UID="${USER_UID:-1000}" && \
    USER_GID="${USER_GID:-1000}" && \
    groupadd --gid "${USER_GID}" "${USERNAME}" && \
    useradd \
        --uid "${USER_UID}" \
        --gid "${USER_GID}" \
        --create-home \
        --shell /bin/bash \
        "${USERNAME}"

# ==================================================
# Python virtual environment
# ==================================================
RUN python -m venv "${VIRTUAL_ENV}" && \
    pip install --upgrade pip

# ==================================================
# Git configuration
# ==================================================
RUN git config --system --add safe.directory /workspace

# ==================================================
# Application installation
# ==================================================
WORKDIR ${BAW_HOME}

COPY . .

RUN git config --system core.excludesFile \
        "${BAW_HOME}/baw/templates/.gitignore" && \
    pip install -e ".[dev,doc]" && \
    baw --help

# ==================================================
# Runtime directories
# ==================================================
RUN mkdir -p \
        /workspace \
        "${BAW_TMP}" \
        "${BAW_OUTPUT}" \
        "${PYLINTHOME}" && \
    chown -R "${USER_UID:-1000}:${USER_GID:-1000}" \
        /workspace \
        "${BAW_TMP}" \
        "${BAW_OUTPUT}" \
        "${PYLINTHOME}" \
        "/home/${USERNAME}"

# ==================================================
# Runtime
# ==================================================
ENV HOME=/home/${USERNAME}

WORKDIR /workspace

USER ${USERNAME}

CMD ["/bin/bash"]
