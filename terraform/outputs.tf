output "api_url" {
  description = "HTTP URL for the FastAPI message endpoint."
  value       = "http://${aws_instance.app.public_ip}:8000/message"
}

output "instance_id" {
  description = "EC2 instance ID (also usable with AWS Systems Manager)."
  value       = aws_instance.app.id
}

output "dynamodb_table_name" {
  description = "DynamoDB table used by the application."
  value       = aws_dynamodb_table.storage.name
}

output "vpc_id" {
  description = "ID of the created VPC."
  value       = aws_vpc.vpc.id
}