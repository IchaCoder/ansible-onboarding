output "public_ip_addresses" {
  description = "Public IPv4 addresses of the mini finance VMs"
  value       = [for instance in aws_instance.vm : instance.public_ip]
}

