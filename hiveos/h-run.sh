#!/usr/bin/env bash
# HiveOS run script for cpuminer-opt-supr
# Multi-algo CPU Miner by ocminer (admin@suprnova.cc)

cd `dirname $0`

[ -t 1 ] && [ -f /hive/sbin/colors ] && . /hive/sbin/colors

. h-manifest.conf
. h-config.sh

# h-config.sh sources the per-rig config; POOL_URL/WALLET/ALGO/PASS/THREADS/EXTRA
# should now be set. Validate before exec — bare `cpuminer -o ""` dies before it
# can log a useful error, which historically looked like "the binary won't start".

if [[ ! -f "$MINER_BIN" ]]; then
    echo "ERROR: miner binary not found at $MINER_BIN"
    echo "Expected layout: /hive/miners/custom/cpuminer-opt-supr/cpuminer-opt-supr"
    exit 1
fi
chmod +x "$MINER_BIN"

if [[ -z "$POOL_URL" ]]; then
    echo "ERROR: POOL_URL is empty — set Pool URL in the flight sheet"
    echo "  CUSTOM_URL='$CUSTOM_URL'"
    exit 1
fi
if [[ -z "$WALLET" ]]; then
    echo "ERROR: WALLET is empty — set Wallet/template in the flight sheet"
    echo "  CUSTOM_TEMPLATE='$CUSTOM_TEMPLATE'"
    exit 1
fi
if [[ -z "$ALGO" ]]; then
    echo "ERROR: ALGO is empty — set Hash algorithm in the flight sheet"
    exit 1
fi

# CPU-feature sanity check. The packaged binary is built with -march=x86-64-v2
# -maes, which requires SSE4.2 + AES-NI. Old mining-rig CPUs (some Pentium /
# Celeron / pre-2010 Intel / pre-Bulldozer AMD) lack AES-NI and the binary
# SIGILLs on first AES instruction, looking exactly like "binary won't start".
if [[ -r /proc/cpuinfo ]]; then
    if ! grep -q '^flags.*\baes\b' /proc/cpuinfo; then
        echo "WARNING: CPU does not advertise AES-NI (aes flag in /proc/cpuinfo)."
        echo "         The packaged binary requires AES-NI and will crash with SIGILL."
        echo "         CPU model: $(grep -m1 '^model name' /proc/cpuinfo | cut -d: -f2- | sed 's/^ //')"
    fi
    if ! grep -q '^flags.*\bsse4_2\b' /proc/cpuinfo; then
        echo "WARNING: CPU does not advertise SSE4.2 — binary will SIGILL."
    fi
fi

MINER_CMD="$MINER_BIN -a $ALGO -o $POOL_URL -u $WALLET -p $PASS"
[[ -n "$THREADS" ]] && MINER_CMD="$MINER_CMD $THREADS"
MINER_CMD="$MINER_CMD --api-bind=127.0.0.1:4048"
[[ -n "$EXTRA" ]] && MINER_CMD="$MINER_CMD $EXTRA"

echo "Starting cpuminer-opt-supr v${CUSTOM_VERSION}"
echo "  Algorithm: $ALGO"
echo "  Pool:      $POOL_URL"
echo "  Wallet:    $WALLET"
echo "  Threads:   ${THREADS:-(auto)}"
echo "  Extra:     ${EXTRA:-(none)}"
echo "  Command:   $MINER_CMD"
echo ""

exec $MINER_CMD 2>&1
