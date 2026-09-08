# Have to add the following data statements block since my aws account's 
# default subnets are NOT flagged DefaultForAz: true
# Also, add line#21 subnet_id = data.aws_subnets.default.ids[0]

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_instance" "this" {
    ami = var.ami_id # mandatory
    instance_type = var.instance_type # mandatory
    vpc_security_group_ids = var.sg_ids # mandatory
    subnet_id   = data.aws_subnets.default.ids[0]
    #added the following line, since a new ec2 instance doesn't have a public IP
    associate_public_ip_address = true
    tags = var.tags # optional
}

# had to add the folloiwng data block to output the vpc_id 
data "aws_subnet" "this" {
  id = aws_instance.this.subnet_id
}