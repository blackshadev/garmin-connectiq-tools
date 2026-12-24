# syntax=docker/dockerfile:1
# based on https://github.com/matco/connectiq-tester/blob/master/Dockerfile

FROM alpine:3.21 AS installer_sdk

RUN apk -U --no-cache add \
    curl \
    jq \
    unzip \
    tar

ENV CONNECT_IQ_VERSION=9.3.0
ENV CONNECT_IQ_HOME=/connectiq

# Download SDK
COPY downloader.sh /root/downloader.sh
RUN /root/downloader.sh

FROM alpine:3.21 AS installer_devices

RUN apk -U --no-cache add \
    ca-certificates \
    curl \
    sudo

ARG CONNECT_IQ_SDK_MANAGER_VERSION=v0.8.4

RUN curl -fsSL https://raw.githubusercontent.com/lindell/connect-iq-sdk-manager-cli/master/install.sh -o /tmp/install.sh \
    && sh /tmp/install.sh "${CONNECT_IQ_SDK_MANAGER_VERSION}" \
    && rm /tmp/install.sh

RUN --mount=type=secret,id=garmin_username,env=GARMIN_USERNAME \
    --mount=type=secret,id=garmin_password,env=GARMIN_PASSWORD \
    connect-iq-sdk-manager agreement accept \
    && connect-iq-sdk-manager login \
    && connect-iq-sdk-manager device download --download-all

FROM alpine:3.21

ENV CONNECT_IQ_HOME=/connectiq
ENV PATH=${PATH}:${CONNECT_IQ_HOME}/bin

COPY --from=installer_sdk /connectiq ${CONNECT_IQ_HOME}

RUN mkdir -p /root/.Garmin/ConnectIQ/Devices
COPY --from=installer_devices /root/.Garmin/ConnectIQ/Devices /root/.Garmin/ConnectIQ/Devices

RUN apk -U --no-cache add \
	openjdk17-jre-headless \
    fontconfig ttf-dejavu

ENTRYPOINT [ "/bin/sh" ]

