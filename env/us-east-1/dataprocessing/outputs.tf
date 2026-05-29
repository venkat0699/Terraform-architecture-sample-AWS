output "glue_role_arn" {
  value = module.glue_role.role_arn
}

output "step_function_role_arn" {
  value = module.step_function_role.role_arn
}

output "glue_policy_arn" {
  value = module.glue_policy.policy_arn
}

output "step_function_policy_arn" {
  value = module.step_function_policy.policy_arn
}
