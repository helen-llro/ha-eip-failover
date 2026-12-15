
#!/bin/bash

# Manual Elastic IP Failover

REGION="us-east-1"
EIP_ALLOCATION_ID="eipalloc-058037733be45b7b6"
STANDBY_INSTANCE_ID="i-0ee03eae92bce3922"

echo "Starting manual failover..."

# Get current EIP association
ASSOCIATION_ID=$(aws ec2 describe-addresses \
    --region "$REGION" \
    --allocation-ids "$EIP_ALLOCATION_ID" \
    --query 'Addresses[0].AssociationId' \
    --output text)

# Disassociate EIP from current instance
if [ "$ASSOCIATION_ID" != "None" ]; then
    aws ec2 disassociate-address \
        --region "$REGION" \
        --association-id "$ASSOCIATION_ID"
fi

# Associate EIP with standby
aws ec2 associate-address \
    --region "$REGION" \
    --allocation-id "$EIP_ALLOCATION_ID" \
    --instance-id "$STANDBY_INSTANCE_ID"

echo "Failover completed!"
