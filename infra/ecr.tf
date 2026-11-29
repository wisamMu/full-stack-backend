resource "aws_ecr_repository" "api" {
  name                 = "fullstack-api"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true
}
