# Variables
variable "env" {
    type = string
}

variable "project" { 
    type = string 
}

variable "shortend_region" {
   type = string
}

variable "database_username" {
  description = "Master username for the database"
  type        = string
  default     = "postgres"
}

variable "database_name" {
  description = "Name of the database"
  type        = string
  default     = "dbetl"
}

variable "engine_version" {
  type        = string
  default     = "16.6"
}

variable "engine_mode" {
  type        = string
  default     = "provisioned"
}

variable "rds_sg_id" {
  type        = list(string)
}

variable "db_subnet_group_name" {
  type        = string
}

variable "common_tags" {
    type = map(any)
}



#Monitoring

variable "critical_cpu_consumedthreshold" {
  default = "90"
}

variable "critical_memory_consumedthreshold" {
  default = "10"
}

variable "critical_db_connections_threshold" {
  default = "10"
}

variable "cpu_evaluation_periods" {
  default = 1
}

variable "cpu_period" {
  default = 300
}

variable "memory_evaluation_periods" {
  default = 1
}

variable "memory_period" {
  default = 300
}

variable "ok_actions" {
  default = []
}

variable "actions_enabled" {
  default = "true"
}

variable "alarm_actions" {
  default = []
}

variable "dbconnections_evaluation_periods" {
  default = 1
}

variable "dbconnections_period" {
  default = 300
}

variable "dbconnections_threshold" {
  default = 200
}
variable "treat_missing_data" {
  default = "notBreaching"
}

# New variable for SNS email subscription
variable "alarm_email" {
  description = "Email address to receive alarm notifications"
  type        = string
}

# Log Group variables
variable "log_retention_days" {
  description = "Retention period for RDS logs in CloudWatch"
  default     = 7
}
