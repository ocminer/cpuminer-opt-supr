#!/usr/bin/env bash
# MMPOS (Minerstat) stats script for cpuminer-opt-supr

MINER_DIR="$(cd "$(dirname "$0")" && pwd)"
API_HOST="${API_HOST:-127.0.0.1}"
API_PORT="${API_PORT:-4048}"

# Get stats from cpuminer API
get_stats() {
    local response
    response=$(echo "summary" | nc -w 2 $API_HOST $API_PORT 2>/dev/null)
    
    if [[ -z "$response" ]]; then
        echo '{"hashrate":0,"accepted":0,"rejected":0,"uptime":0}'
        return
    fi
    
    # Parse API response
    local khs=$(echo "$response" | grep -oP 'KHS=\K[0-9.]+' | head -1)
    local accepted=$(echo "$response" | grep -oP 'Accepted=\K[0-9]+' | head -1)
    local rejected=$(echo "$response" | grep -oP 'Rejected=\K[0-9]+' | head -1)
    local uptime=$(echo "$response" | grep -oP 'Elapsed=\K[0-9]+' | head -1)
    local diff=$(echo "$response" | grep -oP 'Diff=\K[0-9.]+' | head -1)
    
    # Convert KH/s to H/s
    local hashrate=0
    if [[ -n "$khs" ]]; then
        hashrate=$(echo "$khs * 1000" | bc 2>/dev/null || echo "0")
    fi
    
    [[ -z "$accepted" ]] && accepted=0
    [[ -z "$rejected" ]] && rejected=0
    [[ -z "$uptime" ]] && uptime=0
    [[ -z "$diff" ]] && diff=0
    
    # Get CPU temperature
    local temp=0
    for zone in /sys/class/thermal/thermal_zone*/temp; do
        if [[ -f "$zone" ]]; then
            local t=$(cat "$zone" 2>/dev/null)
            t=$((t / 1000))
            [[ $t -gt $temp ]] && temp=$t
        fi
    done
    
    # Output JSON
    cat << EOF
{
    "hashrate": $hashrate,
    "hashrate_unit": "H/s",
    "accepted": $accepted,
    "rejected": $rejected,
    "uptime": $uptime,
    "difficulty": $diff,
    "temperature": $temp,
    "algorithm": "xelishashv3",
    "miner": "cpuminer-opt-supr",
    "version": "1.48"
}
EOF
}

# Output stats
get_stats
