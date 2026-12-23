import os
import datetime
import boto3

ec2 = boto3.client("ec2")
VN = datetime.timezone(datetime.timedelta(hours=7))

def lambda_handler(event, context):
    allocation_id = os.environ["ALLOCATION_ID"]
    standby_id = os.environ["STANDBY_ID"]
    reason = (event or {}).get("reason", "goi thu cong")

    addr = ec2.describe_addresses(AllocationIds=[allocation_id])["Addresses"][0]
    old_id = addr.get("InstanceId", "none")

    if old_id == standby_id:
        print(f"SKIP: EIP da o standby {standby_id}, ly do goi: {reason}")
        return {"status": "skipped"}

    resp = ec2.associate_address(
        AllocationId=allocation_id,
        InstanceId=standby_id,
        AllowReassociation=True,
    )

    now = datetime.datetime.now(VN).strftime("%Y-%m-%d %H:%M:%S")
    print(f'FAILOVER_EVENT time={now} reason="{reason}" old={old_id} new={standby_id}')
    return {"status": "ok", "association_id": resp["AssociationId"]}
