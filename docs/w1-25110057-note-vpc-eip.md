AWS Networking Components
1. Amazon VPC (Virtual Private Cloud)

Amazon VPC is a service that allows users to create a logically isolated virtual network within the AWS Cloud. It provides control over networking resources, including IP address ranges, subnets, route tables, and network gateways. A VPC belongs to a single AWS Region but can span multiple Availability Zones. It also supports security features such as Security Groups and Network ACLs.

2. Subnet

A subnet is an isolated segment of a VPC with its own range of IP addresses (CIDR block). A VPC can be divided into multiple subnets to organize network resources. Each subnet belongs to only one Availability Zone and can be classified into two types:
- Public subnet: Allows resources to communicate with the internet through an Internet Gateway, based on its route table and network configuration.
- Private subnet: Does not provide direct inbound or outbound internet access through an Internet Gateway.
Each subnet must be associated with a route table that determines how network traffic is directed.

3. Internet Gateway (IGW)

An Internet Gateway is a scalable, redundant, and highly available VPC component that enables communication between instances in a VPC and the public internet. It serves two main purposes:
- Provides a target in the VPC route table for internet traffic.
- Performs network address translation for instances assigned public IPv4 addresses.
An Internet Gateway must be attached to a VPC, and the appropriate routing and public IP configuration are required for internet connectivity.

4. Security Group

A Security Group is a virtual firewall that controls inbound and outbound network traffic to and from an EC2 instance. It operates at the instance level and uses rules based on ports, protocols, and source IP addresses.

Important characteristics:
- Supports allow rules only; all inbound traffic is denied by default unless allowed by a rule.
- Is stateful, meaning return traffic is automatically allowed.
- Can be assigned to multiple EC2 instances.
- Controls traffic without operating inside the guest operating system.
5. Elastic IP Address (EIP)

An Elastic IP is a static public IPv4 address designed for dynamic cloud computing. It provides a persistent public IP address for an EC2 instance within the same AWS Region.

Unlike a normal public IPv4 address, an Elastic IP remains allocated to the AWS account until it is explicitly released. It can be associated with an instance and helps maintain a consistent public IP address when an instance is stopped and started again.

Conclusion: These five components work together to provide networking and connectivity in AWS. VPC provides the virtual network, subnets organize resources, Internet Gateway enables internet connectivity, Security Groups control network traffic, and Elastic IP provides a persistent public IP address.
