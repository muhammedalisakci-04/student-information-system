#!/usr/bin/env bash
set -euo pipefail

if ! command -v docker >/dev/null 2>&1; then
    printf 'start.sh: Docker CLI is required. See README.md for setup.\n' >&2
    exit 1
fi

if ! docker info --format '{{.ServerVersion}}' >/dev/null 2>&1; then
    printf 'start.sh: Docker daemon is unavailable. Check its status and permissions.\n' >&2
    exit 1
fi

trap 'printf "start.sh: command failed at line %s.\n" "$LINENO" >&2' ERR

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
image="${SIS_IMAGE:-sis-project-app:dev}"

docker build --tag "$image" "$project_root"
docker run --rm --network none "$image" "$@"
