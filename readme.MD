# AWS EC2 Instance

This Terraform module creates an AWS EC2 instance with configurable
AMI, instance type, security groups, and tags.

## Resources Created

- EC2 Instance
- Data source lookup: default VPC
- Data source lookup: subnets in the default VPC
- Data source lookup: subnet details for the created instance (used to derive `vpc_id`)

## Inputs

- **ami_id** (Optional)  
AMI ID to use for the EC2 instance.  
Defaults to: `ami-0220d79f3f480ecf5`

- **instance_type** (Required)  
EC2 instance type.  
Supported values:

  * `t3.micro`
  * `t3.small`
  * `t3.medium`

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

- **vpc_id**  
VPC ID that the instance's subnet belongs to. Resolved via a
`data "aws_subnet"` lookup against the instance's assigned `subnet_id`.

## Usage

```
terraform init
terraform plan
terraform apply
```

## Changelog

### Subnet placement fix
Some AWS accounts' default VPCs have subnets that are not flagged
`DefaultForAz = true` (for example, if the original AWS-managed default
subnets were deleted and recreated by account tooling). In that case,
EC2 cannot implicitly resolve a subnet for the instance and
`RunInstances` fails with:

```
MissingInput: No subnets found for the default VPC '<vpc-id>'. Please specify a subnet.
```

To make the module resilient to this, `ec2.tf` now explicitly looks up
the default VPC and one of its subnets, and passes that subnet to the
instance:

```hcl
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}
```

```hcl
resource "aws_instance" "this" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  vpc_security_group_ids      = var.sg_ids
  subnet_id                   = data.aws_subnets.default.ids[0]
  associate_public_ip_address = true
  tags                        = var.tags
}
```

### Public IP fix
Some default-VPC subnets have `MapPublicIpOnLaunch = false`, so
instances launched into them silently come up with no public IP even
though everything else in the config is correct. `associate_public_ip_address = true`
makes this explicit at the module level instead of depending on the
subnet's own default setting.

Note: `associate_public_ip_address` is a `ForceNew` attribute on
`aws_instance` — changing it on an existing instance causes Terraform
to destroy and recreate the instance (it cannot be applied in-place),
so expect a replace, not an update, the first time this is added to
an existing deployment.

### New `vpc_id` output
Added a data lookup on the instance's own subnet, and a matching
output, so module consumers can retrieve which VPC the instance was
placed into without needing to know subnet-to-VPC mappings themselves:

```hcl
data "aws_subnet" "this" {
  id = aws_instance.this.subnet_id
}
```

```hcl
output "vpc_id" {
  value       = data.aws_subnet.this.vpc_id
  description = "VPC ID that the instance's subnet belongs to"
}
```
