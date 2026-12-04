data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_vpc" "mini_finance" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name    = "${var.vm_name}-vpc"
    Project = var.resource_group_name
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.mini_finance.id
  cidr_block              = var.public_subnet_cidr
  map_public_ip_on_launch = true

  tags = {
    Name    = "${var.vm_name}-public-subnet"
    Project = var.resource_group_name
  }
}

resource "aws_internet_gateway" "mini_finance" {
  vpc_id = aws_vpc.mini_finance.id

  tags = {
    Name    = "${var.vm_name}-igw"
    Project = var.resource_group_name
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.mini_finance.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.mini_finance.id
  }

  tags = {
    Name    = "${var.vm_name}-public-rt"
    Project = var.resource_group_name
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "instance" {
  name        = "${var.vm_name}-sg"
  description = "Allow SSH and HTTP access to the mini finance VM"
  vpc_id      = aws_vpc.mini_finance.id

  ingress {
    description = "SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.vm_name}-sg"
    Project = var.resource_group_name
  }
}

resource "aws_key_pair" "instance" {
  key_name   = "${var.vm_name}-key"
  public_key = file(pathexpand(var.ssh_public_key))

  tags = {
    Project = var.resource_group_name
  }
}

resource "aws_instance" "vm" {
  count                       = 2
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.instance.key_name
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.instance.id]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  tags = {
    Name    = "${var.vm_name}-${count.index + 1}"
    Project = var.resource_group_name
  }
}
