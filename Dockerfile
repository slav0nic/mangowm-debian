# syntax=docker/dockerfile:1
ARG DEBIAN_DIST=forky
FROM debian:${DEBIAN_DIST}

ARG DEBIAN_DIST
ENV DEBIAN_FRONTEND=noninteractive \
    DEBIAN_DIST=${DEBIAN_DIST}

# Copy debian/control first so build dependencies have one source of truth,
# while changes to other debian/ files do not invalidate this layer.
COPY debian/control /usr/local/lib/mangowm-build/debian/control
COPY scripts/install-build-deps.sh /usr/local/lib/mangowm-build/scripts/install-build-deps.sh
RUN bash /usr/local/lib/mangowm-build/scripts/install-build-deps.sh

ARG MANGO_VERSION
ARG BUILD_VERSION=1
ENV MANGO_VERSION=${MANGO_VERSION} \
    BUILD_VERSION=${BUILD_VERSION}

COPY scripts/ /usr/local/lib/mangowm-build/scripts/
COPY debian/ /usr/local/lib/mangowm-build/debian/
RUN bash /usr/local/lib/mangowm-build/scripts/build-in-container.sh
