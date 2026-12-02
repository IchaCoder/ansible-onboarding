output "public_ips" {
  description = "Public IPv4 addresses keyed by Ansible VM role"
  value = {
    for role, instance in aws_instance.vm : role => instance.public_ip
  }
}