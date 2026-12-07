#!/usr/bin/env bash
# HiveOS stats script for cpuminer-opt-supr
# Parses miner output and API for HiveOS dashboard

cd `dirname $0`

. h-manifest.conf
. h-config.sh

API_HOST="127.0.0.1"
API_PORT="4048"

# Get stats from cpuminer API
get_api_stats() {
    local response
    response=$(echo "summary" | nc -w 2 $API_HOST $API_PORT 2>/dev/null)
    echo "$response"
}

# Parse miner log for hashrate
get_log_stats() {
    local LOG_FILE="${CUSTOM_LOG_BASENAME}.log"
    if [[ -f "$LOG_FILE" ]]; then
        # Get last hashrate line
        tail -100 "$LOG_FILE" | grep -E "kh/s|Mh/s|h/s" | tail -1
    fi
}

# Main stats collection
stats_raw=$(get_api_stats)

if [[ -n "$stats_raw" ]]; then
    # Parse API response
    # Format: SUMMARY,Elapsed=XXX,KHS=XXX,Accepted=XXX,Rejected=XXX,...
    
    khs=$(echo "$stats_raw" | grep -oP 'KHS=\K[0-9.]+' | head -1)
    accepted=$(echo "$stats_raw" | grep -oP 'Accepted=\K[0-9]+' | head -1)
    rejected=$(echo "$stats_raw" | grep -oP 'Rejected=\K[0-9]+' | head -1)
    uptime=$(echo "$stats_raw" | grep -oP 'Elapsed=\K[0-9]+' | head -1)
    
    # Convert KH/s to H/s for HiveOS
    if [[ -n "$khs" ]]; then
        hs=$(echo "$khs * 1000" | bc 2>/dev/null || echo "0")
    else
        hs="0"
    fi
    
    [[ -z "$accepted" ]] && accepted=0
    [[ -z "$rejected" ]] && rejected=0
    [[ -z "$uptime" ]] && uptime=0
    
else
    # Fallback to log parsing
    log_line=$(get_log_stats)
    
    if [[ -n "$log_line" ]]; then
        # Parse hashrate from log
        if echo "$log_line" | grep -q "kh/s"; then
            khs=$(echo "$log_line" | grep -oP '[0-9.]+(?=\s*kh/s)' | tail -1)
            hs=$(echo "$khs * 1000" | bc 2>/dev/null || echo "0")
        elif echo "$log_line" | grep -q "Mh/s"; then
            mhs=$(echo "$log_line" | grep -oP '[0-9.]+(?=\s*Mh/s)' | tail -1)
            hs=$(echo "$mhs * 1000000" | bc 2>/dev/null || echo "0")
        else
            hs=$(echo "$log_line" | grep -oP '[0-9.]+(?=\s*h/s)' | tail -1)
            [[ -z "$hs" ]] && hs="0"
        fi
    else
        hs="0"
    fi
    
    accepted=0
    rejected=0
    uptime=0
fi

# Get CPU temperature
cpu_temp=0
if [[ -f /sys/class/thermal/thermal_zone0/temp ]]; then
    cpu_temp=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)
    cpu_temp=$((cpu_temp / 1000))
fi

# Build JSON stats for HiveOS
# HiveOS expects: hs (array), temp (array), fan (array), uptime, ar (accepted/rejected array)
cat << EOF
{
    "hs": [$hs],
    "hs_units": "hs",
    "temp": [$cpu_temp],
    "fan": [0],
    "uptime": $uptime,
    "ar": [$accepted, $rejected],
    "algo": "$ALGO",
    "ver": "$CUSTOM_VERSION"
}
EOF
