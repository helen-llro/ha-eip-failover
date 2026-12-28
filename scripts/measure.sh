#!/bin/bash

EIP="http://3.224.155.190"
OUTPUT="benchmark_results.csv"

CASE_NAME="$1"
RUN="$2"

if [ -z "$CASE_NAME" ] || [ -z "$RUN" ]; then
    echo "Usage: $0 <case-name> <run-number>"
    exit 1
fi

if [ ! -f "$OUTPUT" ]; then
    echo "case,run,start_time,recovery_time,downtime_seconds,http_status,hostname" > "$OUTPUT"
fi

echo "Measuring $CASE_NAME - Run $RUN"
echo "Press Ctrl+C after the website has recovered."

START_TIME=""
RECOVERY_TIME=""
LAST_STATUS=""
HOSTNAME="unknown"

while true; do
    NOW=$(date +%s)
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    BODY=$(mktemp)
    STATUS=$(curl -sS --max-time 3 -o "$BODY" -w "%{http_code}" "$EIP" 2>/dev/null)
    RESULT=$?

    if [ "$RESULT" -ne 0 ]; then
        STATUS="000"
    fi

    if [ "$STATUS" = "200" ]; then
        HOSTNAME=$(grep -o 'Hostname: <b>[^<]*' "$BODY" | sed 's/.*<b>//' | head -n 1)
        [ -z "$HOSTNAME" ] && HOSTNAME="unknown"

        if [ -n "$START_TIME" ]; then
            RECOVERY_TIME="$NOW"
            DOWNTIME=$(python3 -c "print(round($RECOVERY_TIME - $START_TIME, 2))")

            echo "$CASE_NAME,$RUN,$START_TIMESTAMP,$TIMESTAMP,$DOWNTIME,$STATUS,$HOSTNAME" >> "$OUTPUT"

            echo "Recovery detected!"
            echo "Downtime: ${DOWNTIME} seconds"
            echo "Hostname: $HOSTNAME"
            break
        fi
    else
        if [ -z "$START_TIME" ]; then
            START_TIME="$NOW"
            START_TIMESTAMP="$TIMESTAMP"
            echo "Outage detected at $TIMESTAMP (HTTP $STATUS)"
        fi
    fi

    echo "$TIMESTAMP,$STATUS,$HOSTNAME"
    rm -f "$BODY"
    sleep 1
done

echo "Result saved to $OUTPUT"
