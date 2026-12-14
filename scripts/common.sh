#!/usr/bin/env bash

fail() {
    printf '%s: %s\n' "${0##*/}" "$*" >&2
    exit 1
}

load_env() {
    local line key value line_number=0
    local env_file="$PROJECT_ROOT/.env"

    [[ -e "$env_file" ]] || return 0
    while IFS= read -r line || [[ -n "$line" ]]; do
        ((line_number += 1))
        line=${line%$'\r'}
        [[ "$line" =~ ^[[:space:]]*($|#) ]] && continue
        [[ "$line" =~ ^([A-Z_]+)=(.*)$ ]] ||
            fail "Expected NAME=value in .env at line $line_number."
        key=${BASH_REMATCH[1]}
        value=${BASH_REMATCH[2]}
        case "$key" in
            SIS_STACK|SIS_IMAGE|POSTGRES_IMAGE|POSTGRES_USER|POSTGRES_DB|POSTGRES_PASSWORD|SIS_DB_WAIT_SECONDS|SIS_PUBLISH_IMAGE|SIS_RELEASE_TAG|SIS_RELEASE_IMAGE) ;;
            *) fail "Unknown .env setting: $key." ;;
        esac
        if [[ ! -v "$key" ]]; then
            printf -v "$key" '%s' "$value"
        fi
    done < "$env_file"
}

init_project() {
    PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
    load_env
}

require_docker() {
    command -v docker >/dev/null 2>&1 || fail 'Docker CLI is required. See README.md for setup.'
    docker info --format '{{.ServerVersion}}' >/dev/null 2>&1 ||
        fail 'Docker daemon is unavailable. Check its status and permissions.'
}

init_stack() {
    init_project
    SIS_STACK=${SIS_STACK:-sis}
    [[ "$SIS_STACK" =~ ^[a-z0-9][a-z0-9-]{0,39}$ ]] ||
        fail 'SIS_STACK must have 1–40 lowercase letters, digits or hyphens and start with a letter or digit.'

    # The entrypoint scripts read these names after sourcing this file.
    # shellcheck disable=SC2034
    {
        NETWORK_NAME="$SIS_STACK-network"
        VOLUME_NAME="$SIS_STACK-data"
        DB_CONTAINER="$SIS_STACK-postgres"
        APP_CONTAINER="$SIS_STACK-app"
    }
    STACK_LABEL='org.sis-project.stack'

    require_docker
}

lock_stack() {
    lock_resource "$SIS_STACK"
}

lock_resource() {
    local name=$1 lock_dir="${XDG_RUNTIME_DIR:-$HOME/.cache}/sis-project"
    (umask 077 && mkdir -p -- "$lock_dir")
    exec {RESOURCE_LOCK}>"$lock_dir/$name.lock"
    flock --exclusive "$RESOURCE_LOCK"
}

resource_exists() {
    docker "$1" inspect -- "$2" >/dev/null 2>&1
}

assert_owned() {
    local kind=$1 name=$2 format label
    format="{{index .Labels \"$STACK_LABEL\"}}"
    if [[ "$kind" == container ]]; then
        format="{{index .Config.Labels \"$STACK_LABEL\"}}"
    fi
    label=$(docker "$kind" inspect --format "$format" -- "$name")
    [[ "$label" == "$SIS_STACK" ]] ||
        fail "$kind $name belongs to another project. Choose a different SIS_STACK."
}

stop_stack() {
    local remove_data=$1 name container_id running network_id='' remove_volume=false
    local -a container_ids=()

    # Check all labels before changing resources. Use the inspected IDs for
    # containers and the network so a reused name cannot select a new resource.
    for name in "$APP_CONTAINER" "$DB_CONTAINER"; do
        if resource_exists container "$name"; then
            container_id="$(docker container inspect --format '{{.Id}}' -- "$name")"
            assert_owned container "$container_id"
            container_ids+=("$container_id")
        fi
    done

    if resource_exists network "$NETWORK_NAME"; then
        network_id="$(docker network inspect --format '{{.Id}}' -- "$NETWORK_NAME")"
        assert_owned network "$network_id"
    fi

    if [[ "$remove_data" == yes ]] && resource_exists volume "$VOLUME_NAME"; then
        assert_owned volume "$VOLUME_NAME"
        remove_volume=true
    fi

    for container_id in "${container_ids[@]}"; do
        running="$(docker container inspect --format '{{.State.Running}}' -- "$container_id")"
        if [[ "$running" == true ]]; then
            docker container stop -- "$container_id" >/dev/null
        fi
        docker container rm --volumes -- "$container_id" >/dev/null
    done

    if [[ -n "$network_id" ]]; then
        docker network rm -- "$network_id" >/dev/null
    fi

    if "$remove_volume"; then
        assert_owned volume "$VOLUME_NAME"
        docker volume rm -- "$VOLUME_NAME" >/dev/null
    fi
}
