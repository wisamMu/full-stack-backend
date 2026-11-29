terraform {
  backend "s3" {
    key          = "fullstack/backend.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
