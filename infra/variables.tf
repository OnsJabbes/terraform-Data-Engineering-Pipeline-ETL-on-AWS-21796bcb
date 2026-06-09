variable "aws_region" {
  type = string
}

variable "scripts_bucket_base_name" {
  type = string
}

variable "data_bucket_base_name" {
  type = string
}

variable "glue_job1_base_name" {
  type = string
}

variable "glue_job2_base_name" {
  type = string
}

variable "glue_job3_base_name" {
  type = string
}

variable "glue_job4_base_name" {
  type = string
}

variable "rds_instance_base_name" {
  type = string
}

variable "rds_db_name" {
  type = string
}

variable "rds_username" {
  type = string
}

variable "rds_password" {
  type = string
  sensitive = true
}

variable "rds_engine_version" {
  type = string
}

variable "rds_instance_class" {
  type = string
}

variable "rds_allocated_storage" {
  type = number
}
