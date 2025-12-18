#!/usr/bin/env bash
# HiveOS config script for cpuminer-opt-supr

[[ -z $CUSTOM_MINER ]] && CUSTOM_MINER="cpuminer-opt-supr"
[[ -z $CUSTOM_LOG_BASENAME ]] && CUSTOM_LOG_BASENAME="/var/log/miner/$CUSTOM_MINER/$CUSTOM_MINER"
[[ -z $CUSTOM_CONFIG_FILENAME ]] && CUSTOM_CONFIG_FILENAME="/hive/miners/custom/$CUSTOM_MINER/$CUSTOM_MINER.conf"

MINER_DIR="/hive/miners/custom/$CUSTOM_MINER"
MINER_BIN="$MINER_DIR/cpuminer"
MINER_LOG_BASENAME="$CUSTOM_LOG_BASENAME"

# Source flight sheet config
[[ -f $CUSTOM_CONFIG_FILENAME ]] && source $CUSTOM_CONFIG_FILENAME

# Build config from flight sheet
function miner_config_gen() {
    local MINER_CONFIG="$CUSTOM_CONFIG_FILENAME"
    
    # Parse CUSTOM_URL (pool address)
    local POOL_URL="$CUSTOM_URL"
    
    # Parse CUSTOM_TEMPLATE (wallet.worker)
    local WALLET="$CUSTOM_TEMPLATE"
    
    # Parse CUSTOM_PASS (password, default x)
    local PASS="${CUSTOM_PASS:-x}"
    
    # Parse CUSTOM_ALGO (algorithm)
    local ALGO="${CUSTOM_ALGO:-xelishashv3}"
    
    # Parse CUSTOM_USER_CONFIG (extra parameters)
    local EXTRA="$CUSTOM_USER_CONFIG"
    
    # Determine thread count
    local THREADS=""
    if [[ -n "$CUSTOM_THREADS" ]]; then
        THREADS="-t $CUSTOM_THREADS"
    fi
    
    # Write config
    cat > "$MINER_CONFIG" <<EOF
POOL_URL="$POOL_URL"
WALLET="$WALLET"
PASS="$PASS"
ALGO="$ALGO"
THREADS="$THREADS"
EXTRA="$EXTRA"
EOF
}

# Generate config if needed
[[ ! -f $CUSTOM_CONFIG_FILENAME ]] && miner_config_gen
