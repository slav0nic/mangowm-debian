# syntax=docker/dockerfile:1
ARG DEBIAN_DIST=forky
FROM debian:${DEBIAN_DIST}

ARG DEBIAN_DIST
ARG MANGO_VERSION=0.19.22
ARG BUILD_VERSION=1

ENV DEBIAN_FRONTEND=noninteractive \
    DEBIAN_DIST=${DEBIAN_DIST} \
    MANGO_VERSION=${MANGO_VERSION} \
    BUILD_VERSION=${BUILD_VERSION}

# Copy the apt dependency script separately so changes to other scripts or
# debian/ do not invalidate the package-installation layer.
COPY scripts/install-build-deps.sh /usr/local/lib/mangowm-build/scripts/install-build-deps.sh
RUN bash /usr/local/lib/mangowm-build/scripts/install-build-deps.sh

COPY scripts/ /usr/local/lib/mangowm-build/scripts/
COPY debian/ /usr/local/lib/mangowm-build/debian/
RUN bash /usr/local/lib/mangowm-build/scripts/build-in-container.sh
