# AWS EC2 Instance

This Terraform module creates an AWS EC2 instance with configurable
AMI, instance type, security groups, and tags.

## Resources Created
- EC2 Instance

## Inputs

- **ami_id** (Optional)  
  AMI ID to use for the EC2 instance.  
  Defaults to: `ami-0220d79f3f480ecf5`

- **instance_type** (Required)  
  EC2 instance type.  
  Supported values:
  - `t3.micro`
  - `t3.small`
  - `t3.medium`

- **sg_ids** (Required)  
  List of security group IDs to attach to the EC2 instance.

- **tags** (Optional)  
  Map of tags to associate with the EC2 instance.

## Outputs

- **public_ip**  
  Public IP address of the EC2 instance.

- **private_ip**  
  Private IP address of the EC2 instance.

- **instance_id**  
  ID of the EC2 instance created.

## Usage

```bash
terraform init
terraform plan
terraform apply
