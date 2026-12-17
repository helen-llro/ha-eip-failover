#!/bin/bash
# Script do failover cua LanPhuong (nguoi B)
# Chay tu thu muc goc cua repo: bash scripts/measure_failover_LanPhuong.sh
# Luu y: khi curl loi, ma trang thai ghi la 000000 (curl in 000, sau do || echo in them 000)
OUTPUT="scripts/failover_measurement_LanPhuong.csv"
EIP="http://44.196.64.179"
echo "timestamp,http_status,hostname" > "$OUTPUT"
echo "Starting measurement..."
while true; do
  TS=$(date '+%Y-%m-%d %H:%M:%S')
  BODY=$(mktemp)
  CODE=$(curl -sS --max-time 3 -o "$BODY" -w "%{http_code}" "$EIP" || echo "000")
  HOST=$(grep -o 'ip-[0-9-]*\.ec2\.internal' "$BODY" | head -n 1)
  [ -z "$HOST" ] && HOST="unknown"
  echo "$TS,$CODE,$HOST" >> "$OUTPUT"
  rm -f "$BODY"
  sleep 1
done
