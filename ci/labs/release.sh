#!/bin/bash
set -euo pipefail
export BUILD_ID
case "$GIT_REF" in
  refs/heads/dev) target=stage; source=test; export API_PORT=8192 ;;
  refs/heads/prod) target=prod; source=stage; export API_PORT=8193 ;;
  *) exit 0 ;;
esac
export APP_IMAGE="$HUB_REPO:${target/stage/dev}-$GIT_SHA"
mkdir -p evidence
umask 077
dc() { sudo -n --preserve-env=BUILD_ID,DB_PASSWORD,APP_SECRET,APP_IMAGE,API_PORT docker compose -p "alpha-$1" -f ci/labs/stand.yaml "${@:2}"; }
dump_schema() {
  dc "$1" exec -T db pg_dump -U alpha -d alpha --schema-only --no-owner --no-acl --exclude-table=public.flyway_schema_history |
    sed -E '/^\\(un)?restrict /d; /^--/d; /^$/d'
}
migrate() { dc "$1" run --rm --no-deps migration "${@:2}"; }
sudo -n docker build -f ci/labs/migrations.Dockerfile -t "alpha-migrations:$BUILD_ID" .
export DB_PASSWORD="$STAGE_DB_PASSWORD"
if [[ "$source" == test ]]; then
  export DB_PASSWORD="$TEST_DB_PASSWORD"
  dc test up -d --wait db
  migrate test migrate
  API_PORT=8191 dc test pull api
  API_PORT=8191 dc test up -d --wait api
  dc test exec -T api python -c "import json,urllib.request; assert isinstance(json.load(urllib.request.urlopen('http://localhost:8000/api/peaks?region=Caucasus')),list)"
fi
dump_schema "$source" > evidence/reference.sql
if [[ "$target" == prod ]]; then export DB_PASSWORD="$PROD_DB_PASSWORD"; else export DB_PASSWORD="$STAGE_DB_PASSWORD"; fi
dc "$target" up -d --wait db
dump_schema "$target" > evidence/before.sql
if [[ "$target" == prod ]]; then
  # Persist private backups in a named volume, outside public CI artifacts.
  backup="alpha-${BUILD_ID}.dump"
  dc prod exec -T db pg_dump -U alpha -Fc alpha |
    sudo -n docker run --rm -i -v alpha-prod-backups:/backup postgres:16-alpine sh -ec 'umask 077; cat > "/backup/$1.tmp"; pg_restore -l "/backup/$1.tmp" >/dev/null; mv "/backup/$1.tmp" "/backup/$1"; sha256sum "/backup/$1"' sh "$backup" > evidence/backup.sha256
fi
migrate "$target" validate -ignoreMigrationPatterns='*:pending'
if ! cmp -s evidence/reference.sql evidence/before.sql; then
  echo "Schema difference before migration"
fi
migrate "$target" migrate
dump_schema "$target" > evidence/after.sql
diff -u evidence/reference.sql evidence/after.sql
dc "$target" pull api
dc "$target" up -d --wait api
dc "$target" exec -T api python -c "import json,urllib.request; assert isinstance(json.load(urllib.request.urlopen('http://localhost:8000/api/peaks?region=Caucasus')),list)"
