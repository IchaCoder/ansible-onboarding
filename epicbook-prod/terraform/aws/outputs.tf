output "public_ip" {
  description = "Public IPv4 address of the Epicbook EC2 instance"
  value       = aws_instance.epicbook.public_ip
}

output "db_host" {
  description = "Private DNS hostname of the RDS MySQL database"
  value       = aws_db_instance.mysql.address
}

output "db_name" {
  description = "Name of the RDS MySQL database"
  value       = aws_db_instance.mysql.db_name
}

output "db_username" {
  description = "Username for the RDS MySQL database"
  value       = aws_db_instance.mysql.username
}
