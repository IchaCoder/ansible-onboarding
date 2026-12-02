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

resource "aws_vpc" "ansible_adhoc_lab" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "vpc-ansible-adhoc-lab"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.ansible_adhoc_lab.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "subnet-ansible-adhoc-lab"
  }
}

resource "aws_internet_gateway" "ansible_adhoc_lab" {
  vpc_id = aws_vpc.ansible_adhoc_lab.id

  tags = {
    Name = "igw-ansible-adhoc-lab"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.ansible_adhoc_lab.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.ansible_adhoc_lab.id
  }

  tags = {
    Name = "rt-ansible-adhoc-lab"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "ansible_adhoc_lab" {
  name        = "ansible-adhoc-lab"
  description = "SSH access from the Ansible controller"
  vpc_id      = aws_vpc.ansible_adhoc_lab.id

  ingress {
    description = "SSH from Ansible controller"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["154.163.165.107/32"]
  }

  egress {
    description = "Required outbound access"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "sg-ansible-adhoc-lab"
  }
}

resource "aws_security_group" "web_http" {
  name        = "ansible-adhoc-lab-web-http"
  description = "HTTP access for web instances only"
  vpc_id      = aws_vpc.ansible_adhoc_lab.id

  ingress {
    description = "HTTP from the internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Required outbound access"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "sg-ansible-adhoc-lab-web-http"
  }
}

resource "aws_key_pair" "ansible_adhoc" {
  key_name   = "ansible-adhoc-key"
  public_key = file(pathexpand("~/.ssh/id_ed25519.pub"))
}

resource "aws_instance" "vm" {
  for_each = toset(var.vm_roles)

  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.ansible_adhoc.key_name
  subnet_id                   = aws_subnet.public.id
  associate_public_ip_address = true
  vpc_security_group_ids = each.key == "web1" || each.key == "web2" ? [
    aws_security_group.ansible_adhoc_lab.id,
    aws_security_group.web_http.id
  ] : [aws_security_group.ansible_adhoc_lab.id]

  user_data = <<-CLOUD_CONFIG
    #cloud-config
    ssh_pwauth: false
    write_files:
      - path: /etc/ssh/sshd_config.d/60-ansible-adhoc-lab.conf
        permissions: "0644"
        content: |
          PasswordAuthentication no
          KbdInteractiveAuthentication no
          PubkeyAuthentication yes
    runcmd:
      - [systemctl, reload, ssh]
  CLOUD_CONFIG

  tags = {
    Name = each.key
    Role = each.key
  }
}
