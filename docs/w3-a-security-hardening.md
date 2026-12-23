1. Restrict SSH access
Change: Limited inbound SSH (TCP port 22) on ha-eip-web-sg to the administrator's public IP address only (/32).
Reason: Prevents unauthorized IP addresses from reaching SSH on the EC2 instances and reduces the risk of unauthorized access.

2. Close unnecessary ports
Change: Reviewed the Security Groups and kept only the required inbound rules:
ha-eip-web-sg: TCP 80 (HTTP, open to all) and TCP 22 (SSH, administrator IP only).
ha-eip-efs-sg: TCP 2049 (NFS), with ha-eip-web-sg as the only source. It is not exposed to the Internet.
Reason: Reduces the attack surface and limits the services that can be reached from outside.

3. Enable IMDSv2
Change: Set the instance metadata option to "IMDSv2 required" on both EC2 instances, Primary and Standby.
Reason: IMDSv2 uses a session token to access instance metadata, which protects the metadata better and reduces the risk of unauthorized access (for example through SSRF).

4. Enable TLS for the EFS mount
Change: Mount EFS with the tls option:
bash
mount -t efs -o tls "${EFS_ID}:/" /mnt/efs

The /etc/fstab entry keeps the TLS option after the EC2 instance reboots:

${EFS_ID}:/ /mnt/efs efs _netdev,tls 0 0
Reason: Encrypts data in transit between EC2 and EFS and protects it from eavesdropping on the network path.

5. Verification results
The security verification confirmed that SSH access is restricted to the administrator’s IP address through a /32 inbound rule. The ha-eip-web-sg security group allows only ports 80 and 22, while ha-eip-efs-sg allows NFS traffic on port 2049 only from the web security group. Both EC2 instances are configured to require IMDSv2. In addition, EFS is mounted using efs-proxy with TLS enabled to encrypt data in transit. These configurations were verified through the security group inbound rules, EC2 instance metadata settings, and EFS mount evidence screenshots.

6. Remaining limitations
Port 80 is open to all and serves plain HTTP. HTTPS is not configured yet and can be added in a later phase.
The Flask app runs on the built-in development server. A production deployment should use a WSGI server such as Gunicorn.
SSH is restricted to one personal IP address, so the rule must be updated whenever the administrator's network changes.

Conclusion
These changes strengthen the security of the HA Elastic IP system by limiting unauthorized access, reducing the exposed surface and protecting data while it is transferred between EC2 and EFS.
