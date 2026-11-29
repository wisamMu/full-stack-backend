# Random password, stored encrypted in SSM Parameter Store (the EC2 reads it at deploy time)
resource "random_password" "db" {
  length  = 20
  special = false
}

resource "aws_ssm_parameter" "db_password" {
  name  = "/fullstack/db-password"
  type  = "SecureString"
  value = random_password.db.result
}

resource "aws_db_instance" "db" {
  identifier             = "fullstack-db"
  engine                 = "postgres"
  engine_version         = "18"
  instance_class         = "db.t4g.micro"
  allocated_storage      = 20
  db_name                = "fullstack"
  username               = "fullstack"
  password               = random_password.db.result
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = false
  skip_final_snapshot    = true
}
