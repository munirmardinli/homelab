#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
AGENT_LABEL="dev.mardinli.colima"
AGENT_PLIST="$HOME/Library/LaunchAgents/${AGENT_LABEL}.plist"

colima_bin() {
    if [[ -x /opt/homebrew/bin/colima ]]; then
        printf '%s' /opt/homebrew/bin/colima
    elif [[ -x /usr/local/bin/colima ]]; then
        printf '%s' /usr/local/bin/colima
    elif command -v colima >/dev/null 2>&1; then
        command -v colima
    else
        echo "❌ Colima is not installed. Run 'make install'." >&2
        return 127
    fi
}

run_colima() {
    local bin
    bin="$(colima_bin)" || return 1

    if ! launchctl print "gui/$(id -u)/${AGENT_LABEL}" >/dev/null 2>&1; then
        install_schedule
        return
    fi

    launchctl kickstart -k "gui/$(id -u)/${AGENT_LABEL}"
}

install_schedule() {
    local bin log_dir
    bin="$(colima_bin)" || return 1
    log_dir="$REPO_ROOT/assets/logs/cli"
    mkdir -p "$HOME/Library/LaunchAgents" "$log_dir"

    cat >"$AGENT_PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>${AGENT_LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>${REPO_ROOT}/src/settings/colima-watch.sh</string>
  </array>
  <key>WorkingDirectory</key>
  <string>${REPO_ROOT}</string>
  <key>EnvironmentVariables</key>
  <dict>
    <key>HOME</key>
    <string>${HOME}</string>
    <key>PATH</key>
    <string>/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
  </dict>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>ThrottleInterval</key>
  <integer>10</integer>
  <key>StandardOutPath</key>
  <string>${log_dir}/colima-launchd.log</string>
  <key>StandardErrorPath</key>
  <string>${log_dir}/colima-launchd.log</string>
</dict>
</plist>
EOF

    plutil -lint "$AGENT_PLIST"
    brew services stop colima 2>/dev/null || true
    launchctl bootout "gui/$(id -u)/${AGENT_LABEL}" 2>/dev/null || true
    sleep 1
    launchctl bootstrap "gui/$(id -u)" "$AGENT_PLIST"
    echo "Colima LaunchAgent installed."
    echo "It starts Colima automatically after login."
}

remove_schedule() {
    launchctl bootout "gui/$(id -u)/${AGENT_LABEL}" 2>/dev/null || true
    rm -f "$AGENT_PLIST"
    echo "Colima LaunchAgent removed."
}

show_status() {
    if launchctl print "gui/$(id -u)/${AGENT_LABEL}" >/dev/null 2>&1; then
        echo "Colima LaunchAgent is loaded."
    else
        echo "Colima LaunchAgent is not loaded."
    fi
    if command -v colima >/dev/null 2>&1; then
        colima status 2>/dev/null || echo "Colima is not running."
    fi
}

case "${1:-status}" in
    run)
        run_colima
        ;;
    install)
        install_schedule
        ;;
    remove)
        remove_schedule
        ;;
    status)
        show_status
        ;;
    *)
        echo "Usage: $0 [run|install|remove|status]" >&2
        exit 2
        ;;
esac
