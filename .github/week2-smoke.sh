#!/usr/bin/env bash
set -euo pipefail
export SIS_STACK=week2check
export SIS_IMAGE=sis-week2-verify:local

cleanup() {
    local code=$?
    if (( code != 0 )); then
        ./scripts/status.sh || true
        docker logs --tail 20 "$SIS_STACK-postgres" || true
    fi
    ./scripts/stop.sh || true
    if [[ "$(docker volume inspect --format '{{index .Labels "org.sis-project.stack"}}' "$SIS_STACK-data" 2>/dev/null)" == "$SIS_STACK" ]]; then
        docker volume rm "$SIS_STACK-data" >/dev/null || true
    fi
}
trap cleanup EXIT

for script in scripts/*.sh; do
    bash -n "$script"
done
shellcheck scripts/*.sh
echo 'PASS Bash syntax and ShellCheck'
./scripts/status.sh | grep -E "network[[:space:]]+$SIS_STACK-network: absent"

./scripts/start.sh
app_id=$(docker inspect --format '{{.Id}}' "$SIS_STACK-app")
db_id=$(docker inspect --format '{{.Id}}' "$SIS_STACK-postgres")
./scripts/start.sh --help
test "$app_id" = "$(docker inspect --format '{{.Id}}' "$SIS_STACK-app")"
test "$db_id" = "$(docker inspect --format '{{.Id}}' "$SIS_STACK-postgres")"
test "$(docker network inspect --format '{{.Driver}} {{.Internal}}' "$SIS_STACK-network")" = 'bridge true'
test "$(docker network inspect --format '{{len .Containers}}' "$SIS_STACK-network")" = 2
test -z "$(docker port "$SIS_STACK-postgres")"
./scripts/status.sh
echo 'PASS repeated start reused both containers on internal bridge without a host port'

if POSTGRES_PASSWORD=incorrect-password ./scripts/start.sh >/dev/null 2>&1; then
    echo 'Expected invalid database password to fail' >&2
    exit 1
fi
test "$app_id" = "$(docker inspect --format '{{.Id}}' "$SIS_STACK-app")"
test "$db_id" = "$(docker inspect --format '{{.Id}}' "$SIS_STACK-postgres")"
echo 'PASS invalid database credentials do not remove an existing stack'

docker exec "$SIS_STACK-app" psql -X -w -v ON_ERROR_STOP=1 \
    -c 'CREATE TABLE week2_probe (marker text PRIMARY KEY)' \
    -c "INSERT INTO week2_probe VALUES ('retained')"
./scripts/stop.sh
./scripts/stop.sh
./scripts/status.sh
if docker container inspect "$SIS_STACK-app" >/dev/null 2>&1; then
    echo "An expected Docker resource remained after cleanup." >&2
    exit 1
fi
if docker container inspect "$SIS_STACK-postgres" >/dev/null 2>&1; then
    echo "An expected Docker resource remained after cleanup." >&2
    exit 1
fi
if docker network inspect "$SIS_STACK-network" >/dev/null 2>&1; then
    echo "An expected Docker resource remained after cleanup." >&2
    exit 1
fi
docker volume inspect "$SIS_STACK-data" >/dev/null
./scripts/start.sh --help
test "$(docker exec "$SIS_STACK-app" psql -X -w -tAc 'SELECT marker FROM week2_probe')" = retained
echo 'PASS authenticated SQL survived stop and restart'

test "$(docker run --rm --entrypoint /usr/bin/id "$SIS_IMAGE" -u)" = 65532
docker run --rm "$SIS_IMAGE" --help | grep -F 'Student Information System'
echo 'PASS standalone image starts as a non-root user'

./scripts/stop.sh
export SIS_STACK=week2failure
if SIS_IMAGE='invalid:image:tag' ./scripts/start.sh > failed-start.log 2>&1; then
    echo 'Expected application build to fail' >&2
    exit 1
fi
if ! grep -F 'startup stopped. Keeping the PostgreSQL data volume.' failed-start.log; then
    cat failed-start.log >&2
    exit 1
fi
if docker container inspect "$SIS_STACK-postgres" >/dev/null 2>&1; then
    echo "An expected Docker resource remained after cleanup." >&2
    exit 1
fi
if docker network inspect "$SIS_STACK-network" >/dev/null 2>&1; then
    echo "An expected Docker resource remained after cleanup." >&2
    exit 1
fi
docker volume inspect "$SIS_STACK-data" >/dev/null
docker volume rm week2check-data >/dev/null
echo 'PASS failed first startup removes new containers/network and preserves the named volume'
