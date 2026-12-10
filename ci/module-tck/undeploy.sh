#!/usr/bin/env bash
set -euo pipefail

: "${TOOLS_BIN:=/usr/local/bin/odh-platform-tools}"
: "${MODULE_NAME:=modelregistry}"
: "${CLEANUP_TIMEOUT:=5m}"
: "${ARTIFACTS_DIR:=artifacts}"

mkdir -p "$ARTIFACTS_DIR"

"$TOOLS_BIN" module undeploy "$MODULE_NAME" \
    --timeout "$CLEANUP_TIMEOUT" \
    --output json | tee "$ARTIFACTS_DIR/module-undeploy.json"
