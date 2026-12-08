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

# Check ownership of every resource before stopping any of them. Use their IDs
# for removal so a reused name cannot refer to a different resource.
container_ids=()
for name in "$APP_CONTAINER" "$DB_CONTAINER"; do
    if resource_exists container "$name"; then
        container_id="$(docker container inspect --format '{{.Id}}' -- "$name")"
        assert_owned container "$container_id"
        container_ids+=("$container_id")
    fi
done

network_id=''
if resource_exists network "$NETWORK_NAME"; then
    network_id="$(docker network inspect --format '{{.Id}}' -- "$NETWORK_NAME")"
    assert_owned network "$network_id"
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

printf 'Stack %s stopped.\n' "$SIS_STACK"
