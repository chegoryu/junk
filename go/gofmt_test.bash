#!/usr/bin/env bash

set -euo pipefail

# Resolve the runfiles-relative tool path and the real workspace root (the marker
# is a runfiles symlink into the source tree).
cd "${TEST_SRCDIR}/${TEST_WORKSPACE}"
gofmt_bin="$1"
root="$(dirname "$(readlink -f "$2")")"

bad="$("${gofmt_bin}" -l "${root}/go")"
if [[ -n "${bad}" ]]; then
    echo "The following Go files are not gofmt-formatted:" >&2
    echo "${bad}" >&2
    exit 1
fi
