#!/bin/bash
# Builds the Cutefish packages for KintsugiOS in a container of the Ubuntu
# release Linux Mint 27 is based on. Works from a CI job that only reaches the
# Docker daemon of its host: the sources are copied into the container.
#
# STORE  directory ON THE DOCKER HOST for the builds and the result, required
# OUTPUT  name of the directory with the result in there
# CPUS, MEMORY  limits of the container
set -euo pipefail
cd "$(dirname "$0")"

IMAGE=ubuntu:26.04
STORE=${STORE:?set it to a directory on the Docker host}
CPUS=${CPUS:-12}
MEMORY=${MEMORY:-12g}
OUTPUT=${OUTPUT:-output-desktop}
NAME="kintsugios-cutefish-${GITHUB_RUN_ID:-local}-$$"

trap 'docker rm -f "${NAME}" >/dev/null 2>&1 || true' EXIT
# A cancelled job is killed before the line above can clean up. Only old ones:
# another build may run next to this one.
docker container prune -f --filter label=kintsugios-cutefish --filter until=3h >/dev/null || true
docker pull -q "${IMAGE}"
docker create --name "${NAME}" --label kintsugios-cutefish --cpus "${CPUS}" --memory "${MEMORY}" -e JOBS="${CPUS}" -e OUTPUT="${OUTPUT}" \
  -v "${STORE}:/store" "${IMAGE}" bash /repo/build-packages.sh /store >/dev/null
docker cp -q . "${NAME}:/repo"
docker start -a "${NAME}"
rm -rf result && docker cp -q "${NAME}:/result" result
echo "The packages are on the Docker host in ${STORE}/${OUTPUT}"
