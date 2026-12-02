#!/usr/bin/env bash
set -euo pipefail
NAMESPACE="${NAMESPACE:-flight-reservation}"
RELEASE="${1:?Usage: $0 <helm-release-name> [revision]}"
REVISION="${2:-}"
if [[ -n "$REVISION" ]]; then
  helm rollback "$RELEASE" "$REVISION" -n "$NAMESPACE" --wait --timeout 5m
else
  helm rollback "$RELEASE" -n "$NAMESPACE" --wait --timeout 5m
fi
helm status "$RELEASE" -n "$NAMESPACE"
