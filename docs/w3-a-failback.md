Failback Procedure – Primary Recovery
When the primary EC2 instance recovers after a failure, the following procedure is used:
1.	Check primary health: Verify that the primary instance is running, passes status checks and has network connectivity. Confirm that the shared storage is mounted with df -h | grep efs (run sudo mount -a if nothing is printed).
2.	Restart the application: Ensure that the Flask application and Nginx are running:
bash
sudo systemctl restart ha-eip-app
sudo systemctl restart nginx
3.	Verify application functionality: Access the primary instance locally (curl localhost) and confirm that the application works and can read and write data on the shared EFS filesystem.
4.	Check standby operation: Confirm that the standby instance remains healthy and continues serving requests through the Elastic IP.
5.	Return the EIP: The failover Lambda always moves the EIP to the standby instance, so the system is only protected while the primary holds the EIP. After the primary has been stable for a period of time (for example 10 minutes), return the EIP with ./scripts/manual_failover.sh primary.
6.	Verify after failback: Test external access through the Elastic IP and confirm that the application and the EFS data remain available.
Failback policy: Failback is performed manually rather than automatically to prevent repeated IP switching when the primary instance is unstable. The EIP is returned to the primary manually after a stable period.
Expected result: The primary instance recovers and holds the Elastic IP again, and the standby remains available as the backup for the next failure.

