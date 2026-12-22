mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["eu-north-1a"]
    }
  }

  mock_data "aws_ami" {
    defaults = {
      id = "ami-0123456789abcdef0"
    }
  }
}

run "valid_ingress_cidr" {
    command = plan

    variables {
        allowed_ingress_cidr = "86.121.79.141/32"
    }

    assert{
        condition = length(aws_security_group.app.ingress) == 1
        error_message = "There should be exactly one ingress rule in the security group."
    }

    assert {
        condition     = length(one(aws_security_group.app.ingress).cidr_blocks) == 1 && contains(one(aws_security_group.app.ingress).cidr_blocks, var.allowed_ingress_cidr)
        error_message = "The ingress CIDR block does not match the allowed_ingress_cidr format."
    }
}

run "ingress_cidr_wrong_mask" {
    command = plan

    variables {
      allowed_ingress_cidr = "86.121.79.141/16"
    }

    expect_failures = [
      var.allowed_ingress_cidr
    ]
}

run "ingress_cidr_wrong_format" {
    command = plan

    variables {
      allowed_ingress_cidr = "86.121/32"
    }

    expect_failures = [
      var.allowed_ingress_cidr
    ]
}