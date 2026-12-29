#!/usr/bin/env bash

set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "❌ macOS settings can only be applied on macOS." >&2
  exit 1
fi

sudo -A pmset -a sleep 0
sudo -A pmset -a disablesleep 1
sudo -A pmset -a autorestart 1
sudo -A pmset -a displaysleep 5

echo "✅ macOS server settings applied."
pmset -g
