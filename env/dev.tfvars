###############################################################################
# Environment
###############################################################################
region         = "us-east-1"
aws_account_id = "536697244346"
env = "dev"
project = "ddp"
application = "ddp"
shortend_region = "ue1"
vpc_cidr = "10.0.0.0/16"
customer = "Dash Platform"

vpc_endpoint_service_name = "com.amazonaws.us-east-1.s3"
vpc_endpoint_type = "Gateway"

###############################################################################
# Storage Variables
###############################################################################

remote_network_state_bucket = "dev-ddp-536697244346-tf-state"
remote_network_state_key = "dev/us-east-1/network/terraform.tfstate"
remote_network_state_region = "us-east-1"
alarm_email = "sasireddy@ryvalx.com"

###############################################################################
# Lambda Variables
###############################################################################


###############################################################################
# Glue jobs and Step function
###############################################################################
remote_storage_state_bucket = "dev-ddp-536697244346-tf-state"
remote_storage_state_key = "dev/us-east-1/storage/terraform.tfstate"
remote_storage_state_region = "us-east-1"

remote_serverless_state_bucket = "dev-ddp-536697244346-tf-state"
remote_serverless_state_key = "dev/us-east-1/serverless/terraform.tfstate"
remote_serverless_state_region = "us-east-1"

glue_role_name       = "dev-glue-job-role"
step_function_role_name = "dev-step-function-execution-role"
rds_database_name = "dbetl"
rds_database_port = "5432"

###############################################################################
# EC2
###############################################################################
ami = "ami-04b4f1a9cf54c11d0"
instance_type = "t3.medium"
key_name = "daash-bastion-key"
associate_public_ip_address = "true"
instance_name = "Bastion Host"
root_volume_size = "30"
root_volume_type = "gp3"
public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQCfJMLe4MAJ3TpZD/BKR3NA91bgolJMBFIJZUzwyXUxhLjCaGEIxFv4w43UDBmxOHfbIZo8Yx4tJw3SrAZw2h+J06P4POlls/6At0hkRiQpO5E8KwpcUhcAa8ykJlYDxENycb/nx3mtf6xjcMyJY6roENweICojP6jb88BQaMP9kfhS4HTZuyi5OAGxXgSZ3pyQ3csd2hxgzMhZm1T3wjGRzHvjwyWzKp2Uo6ymaeYWtwHQWJE8miqz66kOewqmJtgZTOYYIRJyA+Zw0QFXe8dh8D0CxD1JsVjOrED9/DPmYB0AnJZn11qktH8/tmRBh5+BhRjYaZU1LF+g+fbhK8L5 sasi@DESKTOP-48JM6MN"