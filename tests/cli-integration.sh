#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

suffix=$(od -An -N 8 -tx1 /dev/urandom | tr -d ' \n')
export SIS_STACK="sis-cli-$suffix"
export SIS_IMAGE="sis-project-app:cli-$suffix"
export POSTGRES_IMAGE=postgres:latest POSTGRES_USER=sis POSTGRES_DB=sis
POSTGRES_PASSWORD=$(od -An -N 24 -tx1 /dev/urandom | tr -d ' \n')
export POSTGRES_PASSWORD SIS_DB_WAIT_SECONDS=90
output=$(mktemp)

cleanup() {
    ./scripts/reset.sh --yes >/dev/null 2>&1 || true
    docker image rm "$SIS_IMAGE" >/dev/null 2>&1 || true
    rm -f -- "$output"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

sis() {
    docker exec "$SIS_STACK-app" sis "$@"
}

expect_status() {
    local expected=$1 actual=0
    shift
    sis "$@" >"$output" 2>&1 || actual=$?
    if (( actual != expected )); then
        printf 'Expected exit %s from sis %s, got %s.\n' "$expected" "$1" "$actual" >&2
        cat "$output" >&2
        exit 1
    fi
}

pass() {
    printf 'PASS %s\n' "$1"
}

header=$'id\tname\tsurname\tdepartment\temail'
first=$'1001\tAli\tO\x27Connor\tCSE\tali@example.edu'
second=$'1002\tEce\tYilmaz\tEE\tece@example.edu'
changed=$'1001\tAli\tO\x27Connor\tSystems Engineering\tali.updated@example.edu'

./scripts/start.sh > /dev/null
test "$(sis list)" = "$header"
pass 'empty database and column headings'

sis add --id 1002 --name Ece --surname Yilmaz --dept EE --email ece@example.edu
sis add --id 1001 --name Ali --surname "O'Connor" --dept CSE --email ali@example.edu
test "$(sis list)" = "$header"$'\n'"$first"$'\n'"$second"
pass 'insert, parameterized text and ordered list'

expect_status 2 add --id 1003 --name Ada --surname Demir --dept CSE --email invalid
expect_status 2 add --name Ada --surname Demir --dept CSE --email ada@example.edu
expect_status 2 update --id 1001
pass 'validation and required options'

expect_status 4 add --id 1001 --name Ada --surname Demir --dept CSE --email ada@example.edu
test "$(sis list)" = "$header"$'\n'"$first"$'\n'"$second"
pass 'duplicate ID leaves existing data intact'

expect_status 4 add --id 1003 --name Ada --surname Demir --dept CSE --email ali@example.edu
test "$(sis list)" = "$header"$'\n'"$first"$'\n'"$second"
pass 'duplicate email leaves existing data intact'

sis update --id 1001 --dept 'Systems Engineering' --email ali.updated@example.edu
test "$(sis list)" = "$header"$'\n'"$changed"$'\n'"$second"
pass 'partial update preserves other columns'

expect_status 4 update --id 1001 --dept 'Must roll back' --email ece@example.edu
test "$(sis list)" = "$header"$'\n'"$changed"$'\n'"$second"
pass 'a failed multi-field update rolls back'

expect_status 3 update --id 9999 --dept CSE
expect_status 3 delete --id 9999
pass 'missing student exit status'

./scripts/stop.sh
./scripts/start.sh > /dev/null
test "$(sis list)" = "$header"$'\n'"$changed"$'\n'"$second"
pass 'stop and restart preserve student data'

sis delete --id 1002
test "$(sis list)" = "$header"$'\n'"$changed"
pass 'delete only affects the requested student'

./scripts/reset.sh --yes
./scripts/reset.sh --yes
if docker volume inspect "$SIS_STACK-data" >/dev/null 2>&1; then
    printf 'The test volume still exists after reset.\n' >&2
    exit 1
fi
./scripts/start.sh > /dev/null
test "$(sis list)" = "$header"
pass 'reset removes the named volume and allows a clean start'
