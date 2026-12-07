#!/usr/bin/env bash
# MMPOS (Minerstat) run script for cpuminer-opt-supr
# XelisHash v3 CPU Miner by ocminer (admin@suprnova.cc)

MINER_DIR="$(cd "$(dirname "$0")" && pwd)"
MINER_BIN="$MINER_DIR/cpuminer-opt-supr"
MINER_LOG="$MINER_DIR/miner.log"

# Default values
ALGO="${ALGO:-xelishashv3}"
POOL="${POOL:-}"
WALLET="${WALLET:-}"
PASS="${PASS:-x}"
WORKER="${WORKER:-}"
THREADS="${THREADS:-}"
EXTRA="${EXTRA:-}"
API_PORT="${API_PORT:-4048}"

# Parse command line arguments (MMPOS style)
while [[ $# -gt 0 ]]; do
    case $1 in
        --algo) ALGO="$2"; shift 2 ;;
        --pool) POOL="$2"; shift 2 ;;
        --wallet) WALLET="$2"; shift 2 ;;
        --pass) PASS="$2"; shift 2 ;;
        --worker) WORKER="$2"; shift 2 ;;
        --threads) THREADS="$2"; shift 2 ;;
        --api-port) API_PORT="$2"; shift 2 ;;
        --extra) EXTRA="$2"; shift 2 ;;
        *) shift ;;
    esac
done

# Validate required parameters
if [[ -z "$POOL" || -z "$WALLET" ]]; then
    echo "ERROR: Pool and wallet are required"
    echo "Usage: $0 --pool <pool_url> --wallet <wallet> [--worker <worker>] [--threads <n>]"
    exit 1
fi

# Build user string
USER="$WALLET"
[[ -n "$WORKER" ]] && USER="$WALLET.$WORKER"

# Check if binary exists
if [[ ! -f "$MINER_BIN" ]]; then
    echo "ERROR: Miner binary not found at $MINER_BIN"
    exit 1
fi

chmod +x "$MINER_BIN"

# Build command
CMD="$MINER_BIN"
CMD="$CMD -a $ALGO"
CMD="$CMD -o $POOL"
CMD="$CMD -u $USER"
CMD="$CMD -p $PASS"
CMD="$CMD --api-bind=127.0.0.1:$API_PORT"

[[ -n "$THREADS" && "$THREADS" != "0" ]] && CMD="$CMD -t $THREADS"
[[ -n "$EXTRA" ]] && CMD="$CMD $EXTRA"

echo "========================================"
echo "cpuminer-opt-supr v1.48"
echo "Multi-algo CPU Miner by ocminer"
echo "========================================"
echo "Algorithm: $ALGO"
echo "Pool: $POOL"
echo "User: $USER"
echo "Threads: ${THREADS:-auto}"
echo "API Port: $API_PORT"
echo "========================================"
echo ""

# Run miner
exec $CMD 2>&1 | tee "$MINER_LOG"
