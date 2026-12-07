terraform {
  required_version = ">= 1.13, < 2.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
}

provider "aws" {
  region              = "us-east-1"
  profile             = "suitsflow-personal"
  allowed_account_ids = [var.aws_account_id]
  default_tags { tags = { Project = "SuitsFlow", Environment = "pilot", ManagedBy = "Terraform" } }
}

# This first stack uses local state to create the remote-state bucket.
# Keep its state private and backed up; migrate it only after the bucket exists.
module "state" {
  source = "../modules/private-bucket"
  name   = "suitsflow-${var.aws_account_id}-us-east-1-tfstate"
}

output "state_bucket" { value = module.state.name }

variable "aws_account_id" {
  description = "Expected AWS account for this deployment."
  type        = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "Supply the 12-digit deployment account ID."
  }
}
