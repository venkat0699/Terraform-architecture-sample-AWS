variable "vpc_id" {
    type = string
}
variable "common_tags" {
    type = map(any)
}
variable "env" {
    type = string
}
variable "project" { 
    type = string 
}
variable "vpc_id_cidr_block" {
    type = string
}
variable "shortend_region" {
   type = string
}