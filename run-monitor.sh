#!/bin/bash
# Wrapper script to run gnss-sdr-monitor outside VS Code snap environment

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MONITOR_BIN="$SCRIPT_DIR/build/src/gnss-sdr-monitor"

if [ ! -f "$MONITOR_BIN" ]; then
    echo "Error: gnss-sdr-monitor not found at $MONITOR_BIN"
    echo "Please build it first: cd $SCRIPT_DIR && mkdir -p build && cd build && cmake .. && make"
    exit 1
fi

# Run in clean environment to avoid snap library conflicts
exec -c env -i \
    HOME="$HOME" \
    USER="$USER" \
    DISPLAY="$DISPLAY" \
    XAUTHORITY="$XAUTHORITY" \
    PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin" \
    LD_LIBRARY_PATH="/lib/x86_64-linux-gnu:/usr/lib/x86_64-linux-gnu" \
    "$MONITOR_BIN" "$@"
