# syntax=docker/dockerfile:1
ARG DEBIAN_DIST=forky
FROM debian:${DEBIAN_DIST}

ARG DEBIAN_DIST
ARG PROJECT=mango
ENV DEBIAN_FRONTEND=noninteractive \
    DEBIAN_DIST=${DEBIAN_DIST} \
    PROJECT=${PROJECT}

# Copy debian/control first so build dependencies have one source of truth,
# while changes to other debian/ files do not invalidate this layer.
COPY ${PROJECT}/debian/control /usr/local/lib/mangowm-build/${PROJECT}/debian/control
COPY scripts/install-build-deps.sh /usr/local/lib/mangowm-build/scripts/install-build-deps.sh
RUN bash /usr/local/lib/mangowm-build/scripts/install-build-deps.sh "${PROJECT}"

ARG VERSION
ARG BUILD_VERSION=1
ENV VERSION=${VERSION} \
    BUILD_VERSION=${BUILD_VERSION}

COPY scripts/ /usr/local/lib/mangowm-build/scripts/
COPY ${PROJECT}/debian/ /usr/local/lib/mangowm-build/${PROJECT}/debian/
RUN bash /usr/local/lib/mangowm-build/scripts/build-in-container.sh "${PROJECT}"
