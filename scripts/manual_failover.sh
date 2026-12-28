#!/bin/bash

REGION="us-east-1"
EIP_ALLOCATION_ID="eipalloc-03860f0101b80d19a"

PRIMARY_INSTANCE_ID="i-03c2a8a1aa2a36d2f"
STANDBY_INSTANCE_ID="i-0ee03eae92bce3922"

TARGET="$1"

case "$TARGET" in
    primary)
        INSTANCE_ID="$PRIMARY_INSTANCE_ID"
        ;;
    standby)
        INSTANCE_ID="$STANDBY_INSTANCE_ID"
        ;;
    *)
        echo "Usage: $0 {primary|standby}"
        exit 1
        ;;
esac

echo "Moving Elastic IP to $TARGET ($INSTANCE_ID)..."

aws ec2 associate-address \
    --region "$REGION" \
    --allocation-id "$EIP_ALLOCATION_ID" \
    --instance-id "$INSTANCE_ID" \
    --allow-reassociation

if [ $? -eq 0 ]; then
    echo "Elastic IP successfully associated with $TARGET."
else
    echo "ERROR: Failed to associate Elastic IP."
    exit 1
fi
