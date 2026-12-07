mock_provider "aws" {}

variables {
  aws_account_id = "222222222222"
  budget_email   = "budget@example.com"
}

run "low_cost_foundation" {
  command = plan
  assert {
    condition     = aws_budgets_budget.personal_monthly.limit_amount == "25" && length(aws_budgets_budget.personal_monthly.notification) == 4
    error_message = "The monthly budget must be $25 with actual and forecast alerts."
  }
  assert {
    condition     = aws_ecr_repository.api.image_tag_mutability == "IMMUTABLE" && !aws_ecr_repository.api.force_delete
    error_message = "Release images must remain immutable and protected against forced deletion."
  }
  assert {
    condition     = aws_ecs_cluster.pilot.name == "suitsflow-pilot"
    error_message = "Only the project ECS cluster should be created."
  }
}
