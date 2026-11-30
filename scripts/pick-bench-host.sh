#!/bin/sh
# pick-bench-host.sh - path-stable shim onto the shared picker. Callers, including
# generated Jenkins jobs, invoke this path; it only forwards to shared.sh.
SELF_DIR="$(cd "$(dirname "$0")" && pwd)"
exec "$SELF_DIR/shared.sh" pick-bench-host.sh "$@"
