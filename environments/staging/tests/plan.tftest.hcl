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
  mock_data "aws_region" {
    defaults = {
      region = "eu-west-1"
    }
  }
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }
}

variables {
  public_access_cidrs = ["203.0.113.10/32"]
}

run "plans_environment" {
  command = plan

  assert {
    condition     = output.cluster_name == "platform-staging"
    error_message = "Unexpected cluster name."
  }
}

run "plans_with_dns_and_admins" {
  command = plan

  variables {
    domain_name          = "example.com"
    admin_principal_arns = ["arn:aws:iam::123456789012:role/admin"]
  }
}

run "rejects_open_api_endpoint" {
  command = plan

  variables {
    public_access_cidrs = ["0.0.0.0/0"]
  }

  expect_failures = [var.public_access_cidrs]
}
