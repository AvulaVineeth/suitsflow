terraform {
  required_version = ">= 1.13, < 2.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
  backend "s3" {
    key          = "pilot/foundation.tfstate"
    region       = "us-east-1"
    profile      = "suitsflow-personal"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region              = "us-east-1"
  profile             = "suitsflow-personal"
  allowed_account_ids = [var.aws_account_id]
  default_tags { tags = { Project = "SuitsFlow", Environment = "pilot", ManagedBy = "Terraform" } }
}

module "documents" {
  source = "../modules/private-bucket"
  name   = "suitsflow-${var.aws_account_id}-us-east-1-documents"
}

resource "aws_ecs_cluster" "pilot" {
  name = "suitsflow-pilot"
  setting {
    name  = "containerInsights"
    value = "disabled"
  }
}

resource "aws_ecr_repository" "api" {
  name                 = "suitsflow/api"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = false
  encryption_configuration { encryption_type = "AES256" }
  image_scanning_configuration { scan_on_push = true }
  lifecycle { prevent_destroy = true }
}

# Only expire untagged images; tagged rollback releases remain intact.
resource "aws_ecr_lifecycle_policy" "api" {
  repository = aws_ecr_repository.api.name
  policy = jsonencode({ rules = [{
    rulePriority = 1, description = "Expire untagged images after 14 days"
    selection    = { tagStatus = "untagged", countType = "sinceImagePushed", countUnit = "days", countNumber = 14 }
    action       = { type = "expire" }
  }] })
}

output "document_bucket" { value = module.documents.name }
output "repository_url" { value = aws_ecr_repository.api.repository_url }
output "cluster_arn" { value = aws_ecs_cluster.pilot.arn }

variable "aws_account_id" {
  description = "Expected AWS account for this deployment."
  type        = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "Supply the 12-digit deployment account ID."
  }
}
