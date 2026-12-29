#!/bin/bash

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -x /opt/homebrew/bin/colima ]]; then
    colima_bin="/opt/homebrew/bin/colima"
elif [[ -x /usr/local/bin/colima ]]; then
    colima_bin="/usr/local/bin/colima"
elif command -v colima >/dev/null 2>&1; then
    colima_bin="$(command -v colima)"
else
    exit 1
fi

while true; do
    if ! "$colima_bin" status >/dev/null 2>&1; then
        "$colima_bin" start >>"$SCRIPT_DIR/../../assets/logs/cli/colima-launchd.log" 2>&1 || true
    fi
    sleep 10
done
