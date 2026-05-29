output "instance_id" {
  value = module.ec2.instance_id
}

output "public_ip" {
  value = module.ec2.public_ip
}

output "ssm_role_arn" {
  value = module.ssm_role.role_arn
}

output "instance_profile_name" {
  value = module.ssm_role.instance_profile_name
}