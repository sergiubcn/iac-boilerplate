variable "aws_region" {
  description = "AWS region where the application resources are created."
  type        = string
  default     = "eu-north-1"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block assigned to the VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR block for the public application subnet."
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.public_subnet_cidr))
    error_message = "public_subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "vpc_name" {
  description = "Name tag and resource-name prefix."
  type        = string
  default     = "boilerplate-vpc"
}

variable "instance_name" {
  description = "Name tag assigned to the EC2 instance."
  type        = string
  default     = "boilerplate-app"
}

variable "instance_type" {
  description = "EC2 instance type for the boilerplate app."
  type        = string
  default     = "t3.micro"
}

variable "dynamodb_table_name" {
  description = "DynamoDB table used by the application."
  type        = string
  default     = "app-storage"

  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]{3,255}$", var.dynamodb_table_name))
    error_message = "dynamodb_table_name must be 3-255 letters, numbers, hyphens, underscores, or periods."
  }
}

variable "allowed_ingress_cidr" {
  description = "Client IPv4 CIDR allowed to call the API (for example, your public IP with /32)."
  type        = string
  default     = "127.0.0.1/32"

  validation {
    condition     = can(cidrnetmask(var.allowed_ingress_cidr)) && can(regex("/32$", var.allowed_ingress_cidr))
    error_message = "allowed_ingress_cidr must be a single valid IPv4 address with a /32 mask."
  }
}
