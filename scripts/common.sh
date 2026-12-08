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
            SIS_STACK|SIS_IMAGE|POSTGRES_IMAGE|POSTGRES_USER|POSTGRES_DB|POSTGRES_PASSWORD|SIS_DB_WAIT_SECONDS) ;;
            *) fail "Unknown .env setting: $key." ;;
        esac
        if [[ ! -v "$key" ]]; then
            printf -v "$key" '%s' "$value"
        fi
    done < "$env_file"
}

init_stack() {
    PROJECT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
    load_env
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

    command -v docker >/dev/null 2>&1 || fail 'Docker CLI is required. See README.md for setup.'
    docker info --format '{{.ServerVersion}}' >/dev/null 2>&1 ||
        fail 'Docker daemon is unavailable. Check its status and permissions.'
}

lock_stack() {
    local lock_dir="${XDG_RUNTIME_DIR:-$HOME/.cache}/sis-project"
    (umask 077 && mkdir -p -- "$lock_dir")
    exec {STACK_LOCK}>"$lock_dir/$SIS_STACK.lock"
    flock --exclusive "$STACK_LOCK"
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
