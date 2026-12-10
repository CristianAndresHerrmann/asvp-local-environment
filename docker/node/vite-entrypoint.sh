#!/usr/bin/env sh
set -eu

HOT_FILE="${VITE_HOT_FILE:-/shared/runtime/hot}"

cleanup() {
    rm -f "${HOT_FILE}"
}

trap cleanup EXIT INT TERM

mkdir -p "$(dirname "${HOT_FILE}")"

"$@" &
CHILD_PID=$!
wait "${CHILD_PID}"
