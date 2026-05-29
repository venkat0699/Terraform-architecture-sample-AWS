# # Outputs
# output "glue_role_arn" {
#   value = aws_iam_role.glue_role.arn
# }

# output "step_function_role_arn" {
#   value = aws_iam_role.step_function_execution_role.arn
# }

output "policy_arn" {
  value = aws_iam_policy.policy.arn
}