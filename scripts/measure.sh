
#!/bin/bash

EIP="http://32.201.173.29"
OUTPUT="failover_measurement.csv"

# CSV header
echo "timestamp,http_status,hostname" > "$OUTPUT"

echo "Starting measurement..."

while true
do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    BODY=$(mktemp)

    HTTP_STATUS=$(curl -sS \
        --max-time 3 \
        -o "$BODY" \
        -w "%{http_code}" \
        "$EIP")

    if [ $? -ne 0 ]; then
        HTTP_STATUS="000"
    fi

    HOSTNAME=$(grep -o 'server=[^< ]*' "$BODY" | head -n 1 | cut -d= -f2)

    if [ -z "$HOSTNAME" ]; then
        HOSTNAME="unknown"
    fi

    echo "$TIMESTAMP,$HTTP_STATUS,$HOSTNAME" >> "$OUTPUT"

    rm -f "$BODY"

    sleep 1
done
