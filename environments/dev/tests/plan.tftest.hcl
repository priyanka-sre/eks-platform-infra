# Runs with a mocked AWS provider: no account, credentials or cost.
mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]
    }
  }
  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }
}

variables {
  public_access_cidrs = ["203.0.113.10/32"]
}

run "plans_dev_environment" {
  command = plan

  assert {
    condition     = output.cluster_name == "platform-dev"
    error_message = "Unexpected cluster name."
  }
}

run "rejects_open_api_endpoint" {
  command = plan

  variables {
    public_access_cidrs = ["0.0.0.0/0"]
  }

  expect_failures = [var.public_access_cidrs]
}
