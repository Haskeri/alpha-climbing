#!/bin/sh
set -eu
image="alpha-lr4:build-$BUILD_ID"
docker_cmd() { sudo -n docker "$@"; }
docker_cmd build --label "org.opencontainers.image.revision=$GIT_SHA" --tag "$image" .
