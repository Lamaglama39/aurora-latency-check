#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/.env" ]; then
    source "$SCRIPT_DIR/.env"
else
    echo "Error: .env file not found in $SCRIPT_DIR"
    exit 1
fi

export PGPASSWORD

calculate_stats() {
    local values=("$@")
    local sum=0
    local count=${#values[@]}
    local min=${values[0]}
    local max=${values[0]}

    for value in "${values[@]}"; do
        sum=$((sum + value))
        if [ "$value" -lt "$min" ]; then
            min=$value
        fi
        if [ "$value" -gt "$max" ]; then
            max=$value
        fi
    done

    local avg=$(echo "scale=2; $sum / $count" | bc)

    local variance_sum=0
    for value in "${values[@]}"; do
        local diff=$(echo "$value - $avg" | bc)
        local squared=$(echo "$diff * $diff" | bc)
        variance_sum=$(echo "$variance_sum + $squared" | bc)
    done
    local variance=$(echo "scale=2; $variance_sum / $count" | bc)
    local std_dev=$(echo "scale=2; sqrt($variance)" | bc)

    echo "  Average: ${avg}ms"
    echo "  Min: ${min}ms"
    echo "  Max: ${max}ms"
    echo "  Std Dev: ${std_dev}ms"
    echo "  Success Rate: ${count}/1000 ($(echo "scale=1; $count * 100 / 1000" | bc)%)"
}

for endpoint in "${ENDPOINTS[@]}"; do
    echo "==================================="
    echo "Testing: $endpoint"

    latencies=()
    successful_tests=0

    for i in $(seq 1000); do
        start=$(date +%s%3N)
        if psql -h "$endpoint" -U "$DB_USER" -d "$DB_NAME" -c "SELECT NOW();" -q > /dev/null 2>&1; then
            end=$(date +%s%3N)
            latency=$((end - start))
            latencies+=($latency)
            ((successful_tests++))
        else
            echo "Try:$i Failed to connect"
        fi
    done

    echo "Statistics:"

    if [ ${#latencies[@]} -gt 0 ]; then
        calculate_stats "${latencies[@]}"
    else
        echo "No successful connections"
    fi
done
