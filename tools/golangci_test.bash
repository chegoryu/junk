#!/usr/bin/env bash

set -euo pipefail

# Resolve runfiles paths from the main workspace runfiles dir, then run the
# hermetic golangci-lint over the real source tree with the hermetic Go SDK.
cd "${TEST_SRCDIR}/${TEST_WORKSPACE}"
golangci="$(readlink -f "$1")"
go_bin="$(readlink -f "$2")"
root="$(dirname "$(readlink -f "$3")")"

export GOROOT="$(dirname "$(dirname "${go_bin}")")"
export PATH="${GOROOT}/bin:${PATH}"
export GOCACHE="${TEST_TMPDIR}/go-build"

cd "${root}"
exec "${golangci}" run ./...
