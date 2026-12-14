#!/usr/bin/env bash
set -euo pipefail

if (( $# > 1 )) || { (( $# == 1 )) && [[ $1 != --use-local ]]; }; then
    printf 'Usage: %s [--use-local]\n' "${0##*/}" >&2
    exit 2
fi

# shellcheck source=scripts/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"

init_project
SIS_PUBLISH_IMAGE=${SIS_PUBLISH_IMAGE:-muhammedalisakci/sis-project-app}
SIS_RELEASE_TAG=${SIS_RELEASE_TAG:-v1.0}

[[ "$SIS_PUBLISH_IMAGE" =~ ^[a-z0-9]+([_-][a-z0-9]+)*/[a-z0-9]+([._-][a-z0-9]+)*$ ]] ||
    fail 'SIS_PUBLISH_IMAGE must be a Docker Hub namespace/repository without a tag.'
[[ "$SIS_RELEASE_TAG" =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]{0,127}$ && "$SIS_RELEASE_TAG" != latest ]] ||
    fail 'SIS_RELEASE_TAG must be a valid Docker tag distinct from latest.'

require_docker
lock_resource "publish-${SIS_PUBLISH_IMAGE/\//--}"
release_image="$SIS_PUBLISH_IMAGE:$SIS_RELEASE_TAG"
latest_image="$SIS_PUBLISH_IMAGE:latest"

if [[ ${1:-} == --use-local ]]; then
    [[ -n ${SIS_RELEASE_IMAGE:-} ]] || fail 'Set SIS_RELEASE_IMAGE to the verified local image.'
    image_id=$(docker image inspect --format '{{.Id}}' -- "$SIS_RELEASE_IMAGE") ||
        fail "Local release image $SIS_RELEASE_IMAGE is unavailable."
    docker image tag -- "$image_id" "$release_image"
    docker image tag -- "$image_id" "$latest_image"
else
    docker build --tag "$release_image" --tag "$latest_image" "$PROJECT_ROOT"
fi

docker push -- "$release_image"
docker push -- "$latest_image"
printf 'Published %s and %s.\n' "$release_image" "$latest_image"
