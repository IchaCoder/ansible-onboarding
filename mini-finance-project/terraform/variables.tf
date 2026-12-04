variable "vm_name" {
  description = "Name used for the mini finance EC2 instance"
  type        = string
  default     = "mini-finance-vm"
}

variable "aws_region" {
  description = "Region for infrastructure deployment"
  type        = string
  default     = "eu-north-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "resource_group_name" {
  description = "Project tag applied to the AWS resources"
  type        = string
  default     = "mini-finance-rg"
}

variable "ssh_public_key" {
  description = "Path to the SSH public key used to access the instance"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"
}
