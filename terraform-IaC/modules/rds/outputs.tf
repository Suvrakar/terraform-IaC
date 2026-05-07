output "db_instance_id" {
  description = "RDS instance ID"
  value       = aws_db_instance.this.id
}

output "db_endpoint" {
  description = "RDS endpoint"
  value       = aws_db_instance.this.endpoint
}

output "db_address" {
  description = "RDS address"
  value       = aws_db_instance.this.address
}

output "db_master_username" {
  description = "Master username"
  value       = aws_db_instance.this.username
}

output "db_master_password" {
  description = "Master password (sensitive)"
  value       = random_password.db_password.result
  sensitive   = true
}

output "db_security_group_id" {
  description = "Security group for RDS"
  value       = aws_security_group.db_sg.id
}

output "db_subnet_group_name" {
  description = "DB subnet group name"
  value       = aws_db_subnet_group.this.name
}
