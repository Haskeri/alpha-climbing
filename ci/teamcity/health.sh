#!/bin/sh
set -eu
image="alpha-lr4:build-$BUILD_ID"
container=$(sudo -n docker run -d "$image")
trap 'sudo -n docker rm -f "$container" >/dev/null' EXIT
for attempt in $(seq 1 45); do
  if sudo -n docker exec "$container" python -c "import urllib.request; print(urllib.request.urlopen('http://127.0.0.1:8000/api/health', timeout=2).read().decode())" 2>/dev/null; then
    exit 0
  fi
  sleep 2
done
sudo -n docker logs --tail 40 "$container"
exit 1
