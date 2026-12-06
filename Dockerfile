# =============================================================================
# C O P Y R I G H T
# -----------------------------------------------------------------------------
# Copyright (c) 2022-2023 by Helmut Konrad Schewe. All rights reserved.
# This file is property of Helmut Konrad Schewe. Any unauthorized copy,
# use or distribution is an offensive act against international law and may
# be prosecuted under federal law. Its content is company confidential.
# =============================================================================


FROM python:3.13-slim

LABEL maintainer="Helmut Konrad Schewe <helmutus@outlook.com>"

# ==================================================
# Build arguments
# ==================================================
ARG USERNAME=developer
ARG UID=1000
ARG GID=1000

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
RUN groupadd --gid "${GID}" "${USERNAME}" && \
    useradd \
        --uid "${UID}" \
        --gid "${GID}" \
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
    chown -R "${UID}:${GID}" \
        /workspace \
        "${BAW_TMP}" \
        "${BAW_OUTPUT}" \
        "${PYLINTHOME}" \
        "${HOME}"

# ==================================================
# Runtime
# ==================================================
WORKDIR /workspace

USER ${USERNAME}

CMD ["/bin/bash"]
