#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# shellcheck source=homebrew.sh
source "$SCRIPT_DIR/homebrew.sh"

BREW_SETUP_YES=1 brewSetup formulae sshpass docker docker-compose colima tailscale
sudo -A brew services start tailscale
bash "$SCRIPT_DIR/colima.sh" install
bash "$SCRIPT_DIR/colima.sh" run
bash "$REPO_ROOT/src/bash/macos.sh"
