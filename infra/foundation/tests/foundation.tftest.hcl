mock_provider "aws" {}

run "low_cost_foundation" {
  command = plan
  assert {
    condition     = aws_ecr_repository.api.image_tag_mutability == "IMMUTABLE" && !aws_ecr_repository.api.force_delete
    error_message = "Release images must remain immutable and protected against forced deletion."
  }
  assert {
    condition     = aws_ecs_cluster.pilot.name == "suitsflow-pilot"
    error_message = "Only the project ECS cluster should be created."
  }
}
