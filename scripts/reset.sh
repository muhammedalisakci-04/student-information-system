#!/usr/bin/env bash
set -euo pipefail

if (( $# > 1 )) || { (( $# == 1 )) && [[ $1 != --yes ]]; }; then
    printf 'Usage: %s [--yes]\n' "${0##*/}" >&2
    exit 2
fi

# shellcheck source=scripts/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"

init_stack
if [[ ${1:-} != --yes ]]; then
    [[ -t 0 ]] || fail 'Pass --yes to delete the stack data in a noninteractive session.'
    printf 'Permanently delete the PostgreSQL data for stack %s? [y/N] ' "$SIS_STACK" >&2
    if ! IFS= read -r answer || [[ ${answer,,} != y && ${answer,,} != yes ]]; then
        fail 'Reset canceled.'
    fi
fi

lock_stack
stop_stack yes
printf 'Stack %s reset.\n' "$SIS_STACK"
