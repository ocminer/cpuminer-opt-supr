#!/usr/bin/env bash
# HiveOS run script for cpuminer-opt-supr
# XelisHash v3 CPU Miner by ocminer (admin@suprnova.cc)

cd `dirname $0`

[ -t 1 ] && . colors

. h-manifest.conf
. h-config.sh

# Source the config file
[[ -f $CUSTOM_CONFIG_FILENAME ]] && source $CUSTOM_CONFIG_FILENAME

# Check if binary exists
if [[ ! -f "$MINER_BIN" ]]; then
    echo "ERROR: Miner binary not found at $MINER_BIN"
    exit 1
fi

# Make sure binary is executable
chmod +x "$MINER_BIN"

# Build command line
MINER_CMD="$MINER_BIN"
MINER_CMD="$MINER_CMD -a $ALGO"
MINER_CMD="$MINER_CMD -o $POOL_URL"
MINER_CMD="$MINER_CMD -u $WALLET"
MINER_CMD="$MINER_CMD -p $PASS"

# Add threads if specified
[[ -n "$THREADS" ]] && MINER_CMD="$MINER_CMD $THREADS"

# Add API for stats
MINER_CMD="$MINER_CMD --api-bind=127.0.0.1:4048"

# Add any extra parameters
[[ -n "$EXTRA" ]] && MINER_CMD="$MINER_CMD $EXTRA"

echo "Starting cpuminer-opt-supr v1.20"
echo "Algorithm: $ALGO"
echo "Pool: $POOL_URL"
echo "Wallet: $WALLET"
echo ""

# Run miner
exec $MINER_CMD 2>&1
