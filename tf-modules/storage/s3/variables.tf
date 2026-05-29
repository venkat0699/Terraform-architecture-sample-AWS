variable "bucket_name" {
  description = "Name of the S3 bucket to create."
  type        = string
}

variable "scripts" {
  description = "Map of script file paths to upload, with keys as S3 keys and values as local file paths."
  type        = map(string)
}

variable "common_tags" {
    type = map(any)
}
