variable "name_prefix" {
  description = "Prefix used to name and tag Epicbook AWS resources"
  type        = string
  default     = "epicbook-prod"
}

variable "aws_region" {
  description = "AWS region for the infrastructure"
  type        = string
  default     = "eu-north-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "db_instance_class" {
  description = "RDS MySQL instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GiB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Name of the MySQL database"
  type        = string
  default     = "bookstore"
}

variable "db_username" {
  description = "RDS master username; RDS generates and manages its password"
  type        = string
  default     = "epicbook_admin"
}

variable "ssh_public_key" {
  description = "Path to the SSH public key used to access EC2"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ssh_cidr_blocks" {
  description = "IPv4 CIDR block allowed to SSH to EC2"
  type        = list(string)
  default     = ["154.163.177.54/32"]
}

variable "vpc_cidr" {
  description = "CIDR block for the Epicbook VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public EC2 subnet"
  type        = string
  default     = "10.20.1.0/24"
}

variable "database_subnet_cidrs" {
  description = "CIDR blocks for private RDS subnets in separate availability zones"
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24"]

  validation {
    condition     = length(var.database_subnet_cidrs) >= 2
    error_message = "RDS requires at least two private subnets in separate availability zones."
  }
}
