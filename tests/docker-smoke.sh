#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

suffix=$(od -An -N 8 -tx1 /dev/urandom | tr -d ' \n')
export SIS_STACK="sis-smoke-$suffix"
export SIS_IMAGE="sis-project-app:smoke-$suffix"
export POSTGRES_IMAGE=postgres:latest POSTGRES_USER=sis POSTGRES_DB=sis
POSTGRES_PASSWORD=$(od -An -N 24 -tx1 /dev/urandom | tr -d ' \n')
export POSTGRES_PASSWORD SIS_DB_WAIT_SECONDS=60

cleanup() {
    ./scripts/stop.sh >/dev/null 2>&1 || true
    docker volume rm "$SIS_STACK-data" >/dev/null 2>&1 || true
    docker image rm "$SIS_IMAGE" >/dev/null 2>&1 || true
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for script in scripts/*.sh; do
    bash -n "$script"
done
shellcheck scripts/*.sh

./scripts/start.sh
app_id=$(docker container inspect --format '{{.Id}}' "$SIS_STACK-app")
db_id=$(docker container inspect --format '{{.Id}}' "$SIS_STACK-postgres")
./scripts/start.sh --help
test "$app_id" = "$(docker container inspect --format '{{.Id}}' "$SIS_STACK-app")"
test "$db_id" = "$(docker container inspect --format '{{.Id}}' "$SIS_STACK-postgres")"
test "$(docker network inspect --format '{{.Driver}} {{.Internal}}' "$SIS_STACK-network")" = 'bridge true'
test -z "$(docker port "$SIS_STACK-postgres")"
./scripts/status.sh

docker exec "$SIS_STACK-app" psql -X -w -v ON_ERROR_STOP=1 \
    -c 'CREATE TABLE week2_probe (marker text PRIMARY KEY)' \
    -c "INSERT INTO week2_probe VALUES ('retained')"
./scripts/stop.sh
./scripts/stop.sh
for container in "$SIS_STACK-app" "$SIS_STACK-postgres"; do
    if docker container inspect "$container" >/dev/null 2>&1; then
        printf 'Container %s remains after stop.\n' "$container" >&2
        exit 1
    fi
done
if docker network inspect "$SIS_STACK-network" >/dev/null 2>&1; then
    printf 'Network %s remains after stop.\n' "$SIS_STACK-network" >&2
    exit 1
fi
docker volume inspect "$SIS_STACK-data" >/dev/null
./scripts/status.sh
./scripts/start.sh --help
test "$(docker exec "$SIS_STACK-app" psql -X -w -tAc 'SELECT marker FROM week2_probe')" = retained
test "$(docker run --rm --entrypoint /usr/bin/id "$SIS_IMAGE" -u)" = 65532
docker run --rm "$SIS_IMAGE" --help
printf 'Docker smoke check passed.\n'
