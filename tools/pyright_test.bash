#!/usr/bin/env bash

set -euo pipefail

# Resolve the real workspace root from the marker symlink, then run the pyright
# launcher (its python env carries the pip deps) over the real source tree.
cd "${TEST_SRCDIR}/${TEST_WORKSPACE}"
checker="$1"
root="$(dirname "$(readlink -f "$2")")"

exec "${checker}" "${root}"
