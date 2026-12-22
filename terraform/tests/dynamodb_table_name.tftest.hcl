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

run "valid_table_name" {
    command = plan

    variables {
        dynamodb_table_name = "dummy-table.test"
    }

    assert{
        condition = var.dynamodb_table_name == "dummy-table.test"
        error_message = "The DynamoDB table name does not match the expected format."
    }
}

run "table_name_too_short" {
    command = plan

    variables {
      dynamodb_table_name = "dt"
    }

    expect_failures = [
      var.dynamodb_table_name
    ]
}

run "table_name_invalid_characters" {
    command = plan

    variables {
      dynamodb_table_name = "dummy-table@123"
    }

    expect_failures = [
      var.dynamodb_table_name
    ]
}