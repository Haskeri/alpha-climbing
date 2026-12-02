#!/bin/bash
# Manual first release: target V2 on stage before deploying the region feature.
set -euo pipefail
export API_PORT=8192 APP_IMAGE="${APP_IMAGE:?set the stage image}" BUILD_ID="${BUILD_ID:?}"
export DB_PASSWORD="${STAGE_DB_PASSWORD:?}" APP_SECRET="${APP_SECRET:?}"
compose=(docker compose -p alpha-stage -f ci/labs/stand.yaml)
docker build -f ci/labs/migrations.Dockerfile -t "alpha-migrations:$BUILD_ID" .
"${compose[@]}" up -d --wait db
"${compose[@]}" run --rm migration -target=2 migrate
"${compose[@]}" exec -T db psql -U alpha -d alpha -c '\d peaks'
