#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."

export SIS_STACK="sis-demo-$$-${RANDOM}"
export SIS_IMAGE="sis-project-app:${SIS_STACK}"
app="${SIS_STACK}-app"
database="${SIS_STACK}-postgres"
network="${SIS_STACK}-network"
volume="${SIS_STACK}-data"

docker info >/dev/null
if docker container inspect "$app" >/dev/null 2>&1 ||
    docker container inspect "$database" >/dev/null 2>&1 ||
    docker network inspect "$network" >/dev/null 2>&1 ||
    docker volume inspect "$volume" >/dev/null 2>&1; then
    printf 'The demo stack name is already in use: %s\n' "$SIS_STACK" >&2
    exit 1
fi

cleanup() {
    local demo_status=$?
    trap - EXIT
    if ! ./scripts/reset.sh --yes; then
        printf 'The disposable stack needs cleanup: %s\n' "$SIS_STACK" >&2
        if (( demo_status == 0 )); then
            demo_status=1
        fi
    fi
    exit "$demo_status"
}
trap cleanup EXIT

printf '\nStarting the disposable stack %s\n' "$SIS_STACK"
./scripts/start.sh
./scripts/status.sh
docker exec "$app" sis --help

printf '\nAdding and listing the example student\n'
docker exec "$app" sis add --id 90226 --name Ada --surname Demo \
    --dept Computing --email ada.demo@example.com
docker exec "$app" sis list

printf '\nUpdating the department\n'
docker exec "$app" sis update --id 90226 --dept Robotics
listing=$(docker exec "$app" sis list)
printf '%s\n' "$listing"
grep -Fq 'Robotics' <<<"$listing"

printf '\nChecking a duplicate ID error\n'
if docker exec "$app" sis add --id 90226 --name Ava --surname Duplicate \
    --dept Mathematics --email ava.demo@example.com; then
    printf 'The duplicate insert unexpectedly succeeded.\n' >&2
    exit 1
fi
if [[ "$(docker exec "$app" sis list)" != "$listing" ]]; then
    printf 'The failed write changed the listing.\n' >&2
    exit 1
fi

printf '\nRepeating start and checking restart persistence\n'
./scripts/start.sh
./scripts/stop.sh
./scripts/start.sh
listing=$(docker exec "$app" sis list)
printf '%s\n' "$listing"
grep -Fq 'ada.demo@example.com' <<<"$listing"
grep -Fq 'Robotics' <<<"$listing"

printf '\nDeleting the example student\n'
docker exec "$app" sis delete --id 90226
listing=$(docker exec "$app" sis list)
printf '%s\n' "$listing"
if grep -Fq 'ada.demo@example.com' <<<"$listing"; then
    printf 'The deleted record is still present.\n' >&2
    exit 1
fi
