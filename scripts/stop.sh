#!/usr/bin/env bash
set -euo pipefail

if (( $# != 0 )); then
    printf 'Usage: %s\n' "${0##*/}" >&2
    exit 2
fi

printf 'Week 1 uses a temporary CLI container. There are no persistent services to stop.\n'
