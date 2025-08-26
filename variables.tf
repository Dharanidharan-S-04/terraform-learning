variable "region" {
    default = "us-east-1"
  }
variable "cidr" {
  default = "10.0.0.0/16"
}

variable "instance_count" {
  description = "Number of EC2 instances to launch"
  type        = number
}

variable "subnets" {
  default = {
    subnet1 = {cidr="10.0.1.0/24",az="us-east-1a"}
    subnet2 = {cidr="10.0.2.0/24",az="us-east-1b"}
  }
}
