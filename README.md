# ConnectIQ tools

A Docker image with the ConnectIQ tools. It does not support the simulator due to missing library files, but all other tools work.

## Usage

This docker image contain all tools for interacting with the Garmin ConnectIQ toolset

`docker run -it ghcr.io/blackshadev/garmin-connectiq-tools:9.3.0`

### Releasing

`java -jar /connectiq/bin/monkeybrains.jar -e -r -w -o $OUTPUT -f $PROJECT -y $DEVELOPER_KEY`

### Compiling / Checking

`java -jar /connectiq/bin/monkeybrains.jar -f $PROJECT -d $DEVICE -o $OUTPUT -y $DEVELOPER_KEY -l $TYPE_CHECK_LEVEL`

## Updating

### Devices

Devices are downloaded during the Docker image build with [connect-iq-sdk-manager](https://github.com/lindell/connect-iq-sdk-manager-cli/tree/master), so no device files are stored in this repository.

Building the image requires Garmin account credentials (the build accepts the ConnectIQ SDK agreement and logs in to download the devices), passed as BuildKit secrets:

```sh
export GARMIN_USERNAME=...
export GARMIN_PASSWORD=...
DOCKER_BUILDKIT=1 docker build \
  --secret id=garmin_username,env=GARMIN_USERNAME \
  --secret id=garmin_password,env=GARMIN_PASSWORD \
  -t garmin-connectiq-tools .
```

The build downloads all available devices with `connect-iq-sdk-manager device download --download-all`.

The publish workflow passes the `GARMIN_USERNAME` and `GARMIN_PASSWORD` GitHub Actions secrets to the build, so publishing a new tag updates the image with the latest devices. A scheduled workflow checks weekly for a new Garmin SDK or newly released devices:
- A new SDK bumps `CONNECT_IQ_VERSION` in the `Dockerfile`, commits the change, and creates an `X.Y.Z` tag.
- New devices without a new SDK create the next `X.Y.Z-1`, `X.Y.Z-2`, etc. tag. If a new SDK is found, the device check is skipped until the next run.
- Devices are compared against the image for the newest release tag, not a mutable `latest` image.

The workflow then triggers the publish workflow for the new tag.

### SDK version

Change the version in the Dockerfile

## Based on

The files here are largely based on [prior work done by matco](https://github.com/matco/connectiq-tester). The difference being I focussed on optimising the docker image some more and I wanted to expose more tools besides only running unit tests in the most strict type checking level