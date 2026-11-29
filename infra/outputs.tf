output "api_url" {
  value = "http://${aws_eip.api.public_ip}"
}

output "instance_id" {
  value = aws_instance.api.id
}

output "db_host" {
  value = aws_db_instance.db.address
}

output "gha_role_arn" {
  value     = aws_iam_role.gha.arn
  sensitive = true
}
