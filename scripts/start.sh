#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=scripts/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"

init_stack
lock_stack

POSTGRES_USER=${POSTGRES_USER:-sis}
POSTGRES_DB=${POSTGRES_DB:-sis}
POSTGRES_IMAGE=${POSTGRES_IMAGE:-postgres:latest}
SIS_IMAGE=${SIS_IMAGE:-sis-project-app:dev}
SIS_DB_WAIT_SECONDS=${SIS_DB_WAIT_SECONDS:-300}

[[ "$POSTGRES_USER" =~ ^[A-Za-z_][A-Za-z0-9_]{0,62}$ &&
    "$POSTGRES_DB" =~ ^[A-Za-z_][A-Za-z0-9_]{0,62}$ ]] ||
    fail 'POSTGRES_USER and POSTGRES_DB must be PostgreSQL identifiers using letters, digits or underscores.'
[[ "$SIS_DB_WAIT_SECONDS" =~ ^[1-9][0-9]{0,2}$ ]] ||
    fail 'SIS_DB_WAIT_SECONDS must be between 1 and 999.'

if [[ -z "${POSTGRES_PASSWORD:-}" ]]; then
    password_file="$PROJECT_ROOT/.env.password.$SIS_STACK"
    if [[ ! -s "$password_file" ]]; then
        (umask 077 && od -An -N 24 -tx1 /dev/urandom | tr -d ' \n' > "$password_file")
    fi
    POSTGRES_PASSWORD=$(< "$password_file")
fi
[[ -n "$POSTGRES_PASSWORD" ]] ||
    fail 'Could not read or generate the PostgreSQL password.'

PGHOST="$DB_CONTAINER"
PGPORT=5432
PGUSER="$POSTGRES_USER"
PGDATABASE="$POSTGRES_DB"
PGPASSWORD="$POSTGRES_PASSWORD"
export POSTGRES_USER POSTGRES_DB POSTGRES_PASSWORD PGHOST PGPORT PGUSER PGDATABASE PGPASSWORD
app_env=(--env PGHOST --env PGPORT --env PGUSER --env PGDATABASE --env PGPASSWORD)

new_network=false
new_db=false
started_db=false
new_app=false
started_app=false
cleanup_on_failure() {
    local code=$?
    if (( code != 0 )); then
        printf 'start.sh: startup stopped. Keeping the PostgreSQL data volume.\n' >&2
        if "$new_app"; then
            docker container rm --force --volumes "$APP_CONTAINER" >/dev/null || true
        elif "$started_app"; then
            docker container stop "$APP_CONTAINER" >/dev/null || true
        fi
        if "$new_db"; then
            docker container rm --force --volumes "$DB_CONTAINER" >/dev/null || true
        elif "$started_db"; then
            docker container stop "$DB_CONTAINER" >/dev/null || true
        fi
        if "$new_network"; then
            docker network rm "$NETWORK_NAME" >/dev/null || true
        fi
    fi
    return "$code"
}
trap cleanup_on_failure EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for container in "$APP_CONTAINER" "$DB_CONTAINER"; do
    if resource_exists container "$container"; then
        assert_owned container "$container"
    fi
done

if resource_exists network "$NETWORK_NAME"; then
    assert_owned network "$NETWORK_NAME"
    network_properties=$(docker network inspect --format '{{.Driver}} {{.Internal}}' "$NETWORK_NAME")
    [[ "$network_properties" == 'bridge true' ]] ||
        fail "Network $NETWORK_NAME must be an internal bridge."
else
    docker network create --internal --driver bridge --label "$STACK_LABEL=$SIS_STACK" "$NETWORK_NAME" >/dev/null
    new_network=true
fi

if resource_exists volume "$VOLUME_NAME"; then
    assert_owned volume "$VOLUME_NAME"
else
    docker volume create --label "$STACK_LABEL=$SIS_STACK" "$VOLUME_NAME" >/dev/null
fi

if resource_exists container "$DB_CONTAINER"; then
    db_image=$(docker container inspect --format '{{.Config.Image}}' "$DB_CONTAINER")
    [[ "$db_image" == "$POSTGRES_IMAGE" ]] ||
        fail 'The existing PostgreSQL container uses a different image. Check compatibility before changing POSTGRES_IMAGE.'
    if [[ "$(docker container inspect --format '{{.State.Running}}' "$DB_CONTAINER")" != true ]]; then
        docker container start "$DB_CONTAINER" >/dev/null
        started_db=true
    fi
else
    if ! docker image inspect -- "$POSTGRES_IMAGE" >/dev/null 2>&1; then
        docker pull -- "$POSTGRES_IMAGE"
    fi
    postgres_mount=$(docker image inspect \
        --format '{{range $path, $_ := .Config.Volumes}}{{println $path}}{{end}}' -- "$POSTGRES_IMAGE")
    case "$postgres_mount" in
        /var/lib/postgresql|/var/lib/postgresql/data) ;;
        *) fail 'Use an official PostgreSQL image with a supported data volume path.' ;;
    esac
    docker container create --name "$DB_CONTAINER" --network "$NETWORK_NAME" \
        --label "$STACK_LABEL=$SIS_STACK" \
        --mount "type=volume,source=$VOLUME_NAME,target=$postgres_mount" \
        --env POSTGRES_USER --env POSTGRES_DB --env POSTGRES_PASSWORD \
        -- "$POSTGRES_IMAGE" >/dev/null
    new_db=true
    docker container start "$DB_CONTAINER" >/dev/null
fi

printf 'Waiting for PostgreSQL in %s...\n' "$DB_CONTAINER"
deadline=$((SECONDS + SIS_DB_WAIT_SECONDS))
until docker exec "$DB_CONTAINER" pg_isready -q -t 1 -h 127.0.0.1 -p 5432 \
    -U "$POSTGRES_USER" -d "$POSTGRES_DB" 2>/dev/null; do
    if [[ "$(docker container inspect --format '{{.State.Running}}' "$DB_CONTAINER")" != true ]]; then
        docker logs --tail 15 "$DB_CONTAINER" >&2
        fail "PostgreSQL stopped before it was ready."
    fi
    if (( SECONDS >= deadline )); then
        fail "PostgreSQL did not become ready within $SIS_DB_WAIT_SECONDS seconds."
    fi
    sleep 1
done

docker build --tag "$SIS_IMAGE" "$PROJECT_ROOT"
image_id=$(docker image inspect --format '{{.Id}}' "$SIS_IMAGE")
if resource_exists container "$APP_CONTAINER" &&
    [[ "$(docker container inspect --format '{{.Image}}' "$APP_CONTAINER")" != "$image_id" ]]; then
    docker container rm --force --volumes "$APP_CONTAINER" >/dev/null
fi

if resource_exists container "$APP_CONTAINER"; then
    if [[ "$(docker container inspect --format '{{.State.Running}}' "$APP_CONTAINER")" != true ]]; then
        docker container start "$APP_CONTAINER" >/dev/null
        started_app=true
    fi
else
    docker container create --name "$APP_CONTAINER" --network "$NETWORK_NAME" \
        --label "$STACK_LABEL=$SIS_STACK" "${app_env[@]}" --entrypoint /usr/bin/sleep \
        "$SIS_IMAGE" infinity >/dev/null
    new_app=true
    docker container start "$APP_CONTAINER" >/dev/null
fi

probe=$(docker exec --env PGCONNECT_TIMEOUT=5 "${app_env[@]}" "$APP_CONTAINER" psql -X -w -tA -c 'SELECT 1') ||
    fail 'The application container could not connect to PostgreSQL. Check the database settings for the existing volume.'
[[ "$probe" == 1 ]] || fail 'The application container did not receive the expected PostgreSQL probe result.'
printf 'PostgreSQL is reachable from %s on %s.\n' "$APP_CONTAINER" "$NETWORK_NAME"

docker exec "${app_env[@]}" "$APP_CONTAINER" /usr/local/bin/sis init >/dev/null ||
    fail 'Could not initialize the PostgreSQL schema.'

trap - EXIT INT TERM
docker exec "${app_env[@]}" "$APP_CONTAINER" /usr/local/bin/sis "$@"
