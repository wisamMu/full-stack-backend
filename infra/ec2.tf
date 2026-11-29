data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "api" {
  ami                    = nonsensitive(data.aws_ssm_parameter.al2023.value)
  instance_type          = "t3.small"
  vpc_security_group_ids = [aws_security_group.api.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name
  tags                   = { Name = "fullstack-api" }

  user_data = <<-EOT
    #!/bin/bash
    dnf install -y docker
    systemctl enable --now docker
  EOT

  lifecycle {
    ignore_changes = [ami]
  }
}

# A fixed public IP, so the web page always knows where the API is
resource "aws_eip" "api" {
  instance = aws_instance.api.id
  domain   = "vpc"
}
