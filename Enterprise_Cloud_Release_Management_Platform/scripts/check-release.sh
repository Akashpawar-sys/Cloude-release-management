#!/usr/bin/env bash
set -Eeuo pipefail
BASE="${1:-http://127.0.0.1:8080}"
curl --fail --show-error "$BASE/health"; echo
curl --fail --show-error "$BASE/about"; echo
