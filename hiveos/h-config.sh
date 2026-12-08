#!/usr/bin/env bash
# HiveOS config script for cpuminer-opt-supr

[[ -z $CUSTOM_MINER ]] && CUSTOM_MINER="cpuminer-opt-supr"
[[ -z $CUSTOM_LOG_BASENAME ]] && CUSTOM_LOG_BASENAME="/var/log/miner/$CUSTOM_MINER/$CUSTOM_MINER"
[[ -z $CUSTOM_CONFIG_FILENAME ]] && CUSTOM_CONFIG_FILENAME="/hive/miners/custom/$CUSTOM_MINER/$CUSTOM_MINER.conf"

MINER_DIR="/hive/miners/custom/$CUSTOM_MINER"
MINER_BIN="$MINER_DIR/cpuminer-opt-supr"
MINER_LOG_BASENAME="$CUSTOM_LOG_BASENAME"

# Build config from flight sheet. Always called by h-run.sh so flight-sheet
# changes (new pool/wallet/algo) are picked up immediately. Earlier versions
# only regenerated when the config file was missing, which silently kept the
# old pool/wallet across flight-sheet edits.
function miner_config_gen() {
    local MINER_CONFIG="$CUSTOM_CONFIG_FILENAME"

    local POOL_URL="$CUSTOM_URL"
    local WALLET="$CUSTOM_TEMPLATE"
    local PASS="${CUSTOM_PASS:-x}"
    local ALGO="${CUSTOM_ALGO:-xelishashv3}"
    local EXTRA="$CUSTOM_USER_CONFIG"

    local THREADS=""
    if [[ -n "$CUSTOM_THREADS" ]]; then
        THREADS="-t $CUSTOM_THREADS"
    fi

    mkdir -p "$(dirname "$MINER_CONFIG")"
    cat > "$MINER_CONFIG" <<EOF
POOL_URL="$POOL_URL"
WALLET="$WALLET"
PASS="$PASS"
ALGO="$ALGO"
THREADS="$THREADS"
EXTRA="$EXTRA"
EOF
}

# Always (re)generate from current flight-sheet env vars when CUSTOM_URL is set.
# HiveOS sets CUSTOM_URL/CUSTOM_TEMPLATE/etc. before invoking h-run.sh, so this
# captures the latest flight-sheet values on every miner start.
if [[ -n "$CUSTOM_URL" ]]; then
    miner_config_gen
fi

# Source the (now current) config so POOL_URL/WALLET/ALGO/etc. are available
# to h-run.sh and h-stats.sh.
[[ -f $CUSTOM_CONFIG_FILENAME ]] && source $CUSTOM_CONFIG_FILENAME
