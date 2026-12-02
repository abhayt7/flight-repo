variable "project_name" {
  type    = string
  default = "flight-reservation"
}
variable "environment" {
  type    = string
  default = "dev"
}
variable "aws_region" {
  type    = string
  default = "ap-south-1"
}
variable "vpc_cidr" {
  type    = string
  default = "10.40.0.0/16"
}
variable "cluster_name" {
  type    = string
  default = "flight-reservation-dev"
}
variable "cluster_version" {
  type    = string
  default = "1.37"
}
variable "cluster_endpoint_public_access_cidrs" {
  description = "Your public egress IP in CIDR notation, e.g. 203.0.113.10/32. Never use 0.0.0.0/0."
  type        = list(string)
}
variable "node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}
variable "node_min_size" {
  type    = number
  default = 2
}
variable "node_desired_size" {
  type    = number
  default = 2
}
variable "node_max_size" {
  type    = number
  default = 3
}
variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}
variable "db_name" {
  type    = string
  default = "flightdb"
}
variable "db_username" {
  type    = string
  default = "flightadmin"
}
variable "db_allocated_storage" {
  type    = number
  default = 20
}
variable "db_backup_retention_days" {
  type    = number
  default = 7
}
