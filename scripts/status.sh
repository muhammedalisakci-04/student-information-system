#!/usr/bin/env bash
set -euo pipefail

if (( $# != 0 )); then
    printf 'Usage: %s\n' "${0##*/}" >&2
    exit 2
fi

# shellcheck source=scripts/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"

init_stack
lock_stack

show_resource() {
    local kind=$1 name=$2 format=$3 details
    if resource_exists "$kind" "$name"; then
        assert_owned "$kind" "$name"
        details="$(docker "$kind" inspect --format "$format" -- "$name")"
    else
        details='absent'
    fi
    printf '  %-9s %s: %s\n' "$kind" "$name" "$details"
}

printf 'Stack %s\n' "$SIS_STACK"
container_format='{{.State.Status}}{{if .State.Health}} (health: {{.State.Health.Status}}){{end}}'
show_resource container "$APP_CONTAINER" "$container_format"
show_resource container "$DB_CONTAINER" "$container_format"
show_resource network "$NETWORK_NAME" 'present (driver: {{.Driver}}, internal: {{.Internal}})'
show_resource volume "$VOLUME_NAME" 'present (driver: {{.Driver}})'
