terraform {
  backend "s3" {
    bucket = "terraform-backend-630185892486-eu-north-1-an"
    region = "eu-north-1"
    key    = "iac-boilerplate/terraform.tfstate"
  }
}