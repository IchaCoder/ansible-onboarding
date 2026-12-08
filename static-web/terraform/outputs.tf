output "public_ip" {
  description = "Public IPv4 address of the static web instance"
  value       = aws_instance.vm.public_ip
}
