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

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "epicbook" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name    = "${var.name_prefix}-vpc"
    Project = var.name_prefix
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.epicbook.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name    = "${var.name_prefix}-public-subnet"
    Project = var.name_prefix
  }
}

resource "aws_subnet" "database" {
  count = length(var.database_subnet_cidrs)

  vpc_id            = aws_vpc.epicbook.id
  cidr_block        = var.database_subnet_cidrs[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name    = "${var.name_prefix}-database-subnet-${count.index + 1}"
    Project = var.name_prefix
  }
}

resource "aws_internet_gateway" "epicbook" {
  vpc_id = aws_vpc.epicbook.id

  tags = {
    Name    = "${var.name_prefix}-igw"
    Project = var.name_prefix
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.epicbook.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.epicbook.id
  }

  tags = {
    Name    = "${var.name_prefix}-public-rt"
    Project = var.name_prefix
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "ec2" {
  name        = "${var.name_prefix}-ec2-sg"
  description = "Allow web and SSH access to the Epicbook EC2 instance"
  vpc_id      = aws_vpc.epicbook.id

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_cidr_blocks
  }

  ingress {
    description = "HTTP access"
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
    Name    = "${var.name_prefix}-ec2-sg"
    Project = var.name_prefix
  }
}

resource "aws_security_group" "database" {
  name        = "${var.name_prefix}-db-sg"
  description = "Allow MySQL access only from the Epicbook EC2 instance"
  vpc_id      = aws_vpc.epicbook.id

  ingress {
    description     = "MySQL from the EC2 security group"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  tags = {
    Name    = "${var.name_prefix}-db-sg"
    Project = var.name_prefix
  }
}

resource "aws_key_pair" "ec2" {
  key_name   = "${var.name_prefix}-key"
  public_key = file(pathexpand(var.ssh_public_key))

  tags = {
    Project = var.name_prefix
  }
}

resource "aws_instance" "epicbook" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.ec2.key_name
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.ec2.id]

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  tags = {
    Name    = "${var.name_prefix}-ec2"
    Project = var.name_prefix
  }
}

resource "aws_db_subnet_group" "epicbook" {
  name       = "${var.name_prefix}-db-subnets"
  subnet_ids = aws_subnet.database[*].id

  tags = {
    Name    = "${var.name_prefix}-db-subnets"
    Project = var.name_prefix
  }
}

resource "aws_db_instance" "mysql" {
  identifier                  = "${var.name_prefix}-mysql"
  engine                      = "mysql"
  instance_class              = var.db_instance_class
  allocated_storage           = var.db_allocated_storage
  storage_type                = "gp3"
  storage_encrypted           = true
  db_name                     = var.db_name
  username                    = var.db_username
  manage_master_user_password = true
  port                        = 3306
  multi_az                    = false

  db_subnet_group_name   = aws_db_subnet_group.epicbook.name
  vpc_security_group_ids = [aws_security_group.database.id]
  publicly_accessible    = false

  deletion_protection       = false
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.name_prefix}-mysql-final"

  tags = {
    Name    = "${var.name_prefix}-mysql"
    Project = var.name_prefix
  }
}
