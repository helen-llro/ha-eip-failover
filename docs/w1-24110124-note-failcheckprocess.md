1. The three main services 
AWS Lambda is a serverless compute service that runs code (Python) when it is invoked, without provisioning or managing servers. This project uses two Lambda functions:
•	ha-eip-healthcheck: checks whether the web application at the Elastic IP is still responding.
•	ha-eip-failover: moves the Elastic IP to the standby instance.
Amazon EventBridge is a serverless event service that triggers other services. It can be used in two ways:
•	On a schedule, for example rate(1 minute), which invokes a Lambda function every minute (the main approach in this project).
•	On an event, for example when a CloudWatch Alarm changes to the ALARM state (the backup approach).
Amazon CloudWatch monitors and records what happens in the system.
•	An Alarm watches an EC2 metric (for example StatusCheckFailed) and changes to ALARM when the condition is met.
•	Logs store every Lambda execution (when a check failed, when the failover happened), which is used to measure the failover time.
2. Boto3 associate_address() and AllowReassociation=True
Boto3 is the AWS SDK for Python, which lets code call AWS services. The EC2 method associate_address() associates an Elastic IP with an EC2 instance.
python
ec2.associate_address(
    AllocationId="eipalloc-xxxx",   # ID of the Elastic IP
    InstanceId="i-yyyy",            # the standby instance
    AllowReassociation=True
)
AllowReassociation=True allows the Elastic IP to be moved to another instance even when it is already associated with the primary instance. With False, AWS returns an error because the IP already has an owner. This is the key operation of the failover: users keep using the same public IP, but the instance that answers changes to the standby.
3. Two ways to detect a failure
	CloudWatch Alarm (StatusCheckFailed)	Lambda health check (calls the web directly)
Detects	Instance failures (hardware, network)	Instance failures and a crashed web server on a running instance (for example nginx stopped)
Speed	Slow, usually several minutes	Fast, about 1 minute plus retry time
Role in this project	Extra monitoring and alerting	Main trigger for the failover
Reason for choosing the Lambda health check as the main method: the service users need is the web application, so checking the web directly is more accurate than checking only the instance status.
4. Failover workflow (main approach)
The failover process starts with Amazon EventBridge, which sends a trigger every minute to invoke the health check Lambda function. The function tries to open http://<EIP>/ three times, waiting up to 3 seconds for each response with a 5-second pause between attempts. If at least one attempt succeeds, the primary instance is considered healthy and nothing happens until the next minute. If all three attempts fail, the function concludes that the primary instance is down and invokes the failover Lambda function.
The failover function reads the Elastic IP Allocation ID and the standby Instance ID from its environment variables, then uses Boto3 to call associate_address() with AllowReassociation=True. Amazon EC2 processes the request by detaching the Elastic IP from the failed primary instance and attaching it to the standby instance. Users keep using the same public IP address, but the traffic now reaches the standby, which resumes serving requests. Because both instances share the same Amazon EFS file system, the standby can access the latest application data immediately, without waiting for an rsync synchronization.
Throughout the process, every health check and every failover is written to CloudWatch Logs, which is also used to measure the failover time. A CloudWatch Alarm on the instance status adds extra monitoring and raises a warning if the primary instance has hardware or network problems.
In short: EventBridge triggers on a schedule, the health check Lambda probes the web, and when the probe fails the failover Lambda calls associate_address(AllowReassociation=True). EC2 reassigns the Elastic IP to the standby, which continues serving requests using the shared data on EFS.
5. Notes
•	The standby must already have the application installed and EFS mounted, otherwise the web will not work even after the IP moves.
•	Failover time = detection time (up to about 1 minute plus 3 retries) + EC2 reassociation time (a few seconds). It will be measured in Week 4.
•	The LabRole permissions for Lambda to call EC2 must be verified (done in Week 1).
