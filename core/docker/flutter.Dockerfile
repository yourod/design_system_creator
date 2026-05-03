ARG FLUTTER_BASE_IMAGE=ghcr.io/cirruslabs/flutter:beta
FROM ${FLUTTER_BASE_IMAGE}

WORKDIR /repo

ENV CI=true \
    PUB_CACHE=/var/cache/pub

RUN mkdir -p /var/cache/pub
