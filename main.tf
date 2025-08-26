provider "aws" {
   region = var.region
}

resource "aws_vpc" "my-vpc" {
  cidr_block = var.cidr

  tags = {
    Name="my-vpc"
  }
}

# resource "aws_subnet" "sb" {
#     count = 2
#     vpc_id = aws_vpc.my-vpc.id
#     cidr_block = cidrsubnet(var.cidr,8,count.index)
#     availability_zone = data.aws_availability_zones.available.names[count.index]
#     map_public_ip_on_launch = true

#     tags = {
#          Name = "subnet-${count.index + 1}"
#     }
# }

resource "aws_subnet" "sb" {
 vpc_id = aws_vpc.my-vpc.id
 for_each = var.subnets
 cidr_block = each.value.cidr
 availability_zone = each.value.az

  tags = {
    Name = each.key
  }

}

resource "aws_internet_gateway" "ig" {
  vpc_id = aws_vpc.my-vpc.id
}

resource "aws_route_table" "rt" {
  vpc_id = aws_vpc.my-vpc.id
  route = {
    cidr_block="0.0.0.0/0"
    gateway_id= "aws_internet_gateway.ig.id"
  }
}

 resource "aws_route_table_association" "rta" {
    count = length(aws_subnet.sb[*].id)
    subnet_id = aws_subnet.sb[count.index].id
    route_table_id = aws_route_table.rt.id

 }
 resource "aws_security_group" "sg" {
    vpc_id = aws_vpc.my-vpc.id
    name="web"

    ingress = {
        description = "HTTP from VPC"
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    ingress {
        description = "SSH"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
   
  }

  resource "aws_instance" "name" {
    count = var.instance_count
    ami = "ami-04b70fa74e45c3917" 
    instance_type = "t2.micro"
    # Pick subnet in round-robin
    subnet_id = element(
        aws_subnet.sb[*].id,
        count.index % length(aws_subnet.sb[*].id)
    )
    vpc_security_group_ids = [aws_security_group.sg.id]

    tags = {
     Name = "instance-${count.index + 1}"
   }
  }

resource "local_file" "public_ips" {
  content  = join("\n", aws_instance.name[*].public_ip)
  filename = "${path.module}/public_ips.txt"
}

resource "local_file" "private_ips" {
  content  = join("\n", aws_instance.name[*].private_ip)
  filename = "${path.module}/private_ips.txt"
}