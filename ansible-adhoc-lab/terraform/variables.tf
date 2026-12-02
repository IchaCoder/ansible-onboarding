variable "vm_roles" {
  type    = list(string)
  default = ["web1", "web2", "app1", "db1"]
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
