# ha-eip-failover

Active-standby high availability for a web application on AWS: two EC2 instances in two Availability Zones, one Elastic IP, shared storage on Amazon EFS, and automatic failover with Lambda and EventBridge.

## Architecture

![Architecture](docs/ha-eip-architecture.png)

## How it works

1. EventBridge invokes `ha-eip-healthcheck` every minute.
2. The function requests `http://<Elastic IP>/` up to 3 times (3 s timeout, 5 s pause).
3. If all attempts fail, it invokes `ha-eip-failover`.
4. `ha-eip-failover` moves the Elastic IP to the standby, or logs `SKIP` if the standby already holds it.
5. CloudWatch collects logs, metrics, an alarm and a dashboard. The alarm does not trigger failover and sends no notification.

## Repository structure

| Path | Content |
|---|---|
| `app/` | Flask notes app (data stored on EFS), nginx and systemd configuration |
| `iac/` | CloudFormation templates: `network-compute.yaml`, `failover.yaml` |
| `lambda/` | Working copies of the function code. The deployed code is the one embedded in `iac/failover.yaml` |
| `scripts/` | Downtime measurement and manual failover scripts |
| `docs/` | Design notes and analysis |
| `worklog/` | Weekly worklogs |
| `evidence/` | Screenshots by week |

## Deployment

Requirements: AWS Academy Learner Lab, region `us-east-1`, key pair `vockey`, existing `LabRole` and `LabInstanceProfile`. Run the commands in CloudShell from the repository folder.

**1. Network and compute stack**

```bash
aws cloudformation deploy --region us-east-1 \
  --stack-name ha-eip-network \
  --template-file iac/network-compute.yaml \
  --parameter-overrides OwnerName=<your-name> MyIp=<your-public-ip>/32

aws cloudformation describe-stacks --stack-name ha-eip-network \
  --query "Stacks[0].Outputs" --output table
```

**2. Automation and monitoring stack** (use the outputs from step 1)

```bash
aws cloudformation deploy --region us-east-1 \
  --stack-name ha-eip-failover-stack \
  --template-file iac/failover.yaml \
  --parameter-overrides \
    AllocationId=<ElasticIpAllocationId> \
    ElasticIp=<ElasticIpAddress> \
    PrimaryInstanceId=<PrimaryInstanceId> \
    StandbyInstanceId=<StandbyInstanceId> \
    LabRoleArn=$(aws iam get-role --role-name LabRole --query Role.Arn --output text)
```

**3. Check:** open `http://<ElasticIpAddress>`. The page shows the hostname and Availability Zone of the serving instance.

## Testing

- Stop the primary instance, or run `sudo systemctl stop nginx` on it.
- Follow the logs: `aws logs tail /aws/lambda/ha-eip-healthcheck --follow`
- After a test, start the primary again and reassociate the Elastic IP with it. Failback is manual: see [docs/w3-a-failback.md](docs/w3-a-failback.md).
- `scripts/measure.sh` and `scripts/manual_failover.sh` contain a hard-coded address and resource IDs. Edit them before use.

## Results

| Scenario | Runs | Downtime (min / max / average) |
|---|---|---|
| Stop primary | 5 | 35 / 84 / 52.8 s |
| Stop nginx | 5 | 35 / 71 / 56.8 s |
| Reboot primary (no IP move) | 1 | 19 s |
| Manual failover (script only, excludes detection) | 3 | 4 s average |

- nginx stopped for about 5–6 s: no failover in 3 of 3 runs.
- Both instances stopped: the Elastic IP still moved to the stopped standby.

Data: [benchmark_results.csv](benchmark_results.csv). Analysis: [docs/w4-analysis.md](docs/w4-analysis.md).

## Limitations and future work

- The standby is not health-checked before failover.
- No notification is sent when failover happens or when both instances are down.
- Detection depends on a 1-minute schedule.

See [docs/w4-29122026-development-direction.md](docs/w4-29122026-development-direction.md).

## Cleanup

Delete the failover stack first, then the network stack. EFS data is deleted with the stack.

```bash
aws cloudformation delete-stack --stack-name ha-eip-failover-stack
aws cloudformation wait stack-delete-complete --stack-name ha-eip-failover-stack
aws cloudformation delete-stack --stack-name ha-eip-network
aws cloudformation wait stack-delete-complete --stack-name ha-eip-network
```

## Team

| Member | Student ID |
|---|---|
| Nguyễn Thanh Thảo | 25110057 |
| Nguyễn Thị Lan Phương | 24110124 |

## Conventions

- Region: us-east-1 (AZ: us-east-1a, us-east-1b)
- EC2: t3.micro, Amazon Linux 2023
- Resource name: ha-eip-<name>
- Tag: Project=ha-eip, Owner=<creator_name>
- IAM: Use LabRole / LabInstanceProfile
