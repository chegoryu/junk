#!/usr/bin/env bash
#
# Wrapper for the rules_go gopackagesdriver. Point GOPACKAGESDRIVER at this
# script so gopls and other go/packages tools resolve Bazel-built packages.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

DRIVER="$(bazel info bazel-bin 2>/dev/null)/external/rules_go+/go/tools/gopackagesdriver/gopackagesdriver_/gopackagesdriver"

if [[ ! -x "$DRIVER" ]]; then
    bazel build @rules_go//go/tools/gopackagesdriver >/dev/null
fi

export BUILD_WORKSPACE_DIRECTORY="$REPO_ROOT"
exec "$DRIVER" "$@"
