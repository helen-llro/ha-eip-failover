import os
import boto3

ec2 = boto3.client("ec2")

def lambda_handler(event, context):
    allocation_id = os.environ["ALLOCATION_ID"]
    standby_id = os.environ["STANDBY_ID"]

    resp = ec2.associate_address(
        AllocationId=allocation_id,
        InstanceId=standby_id,
        AllowReassociation=True,
    )

    print(f"Da chuyen EIP {allocation_id} sang {standby_id}")
    print(resp)
    return {"status": "ok", "association_id": resp["AssociationId"]}
