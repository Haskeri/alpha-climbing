#!/bin/sh
set -eu
case "$GIT_REF" in
  refs/heads/dev) tag=dev ;;
  refs/heads/prod) tag=prod ;;
  *) echo "Build checked. Publication skipped for $GIT_REF"; exit 0 ;;
esac
: "${HUB_REPO:?}" "${HUB_USER:?}" "${HUB_TOKEN:?}"
cfg=$(mktemp -d)
trap 'sudo -n rm -rf -- "$cfg"' EXIT
docker_cmd() { sudo -n docker --config "$cfg" "$@"; }
echo "$HUB_TOKEN" | docker_cmd login --username "$HUB_USER" --password-stdin
image="alpha-lr4:build-$BUILD_ID"
docker_cmd tag "$image" "$HUB_REPO:$tag-$GIT_SHA"
docker_cmd push "$HUB_REPO:$tag-$GIT_SHA"
docker_cmd tag "$image" "$HUB_REPO:$tag"
docker_cmd push "$HUB_REPO:$tag"
