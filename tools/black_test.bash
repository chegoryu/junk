#!/usr/bin/env bash

set -euo pipefail

cd "${TEST_SRCDIR}/${TEST_WORKSPACE}"
black_bin="$1"
root="$(dirname "$(readlink -f "$2")")"

exec "${black_bin}" --check "${root}/py"
