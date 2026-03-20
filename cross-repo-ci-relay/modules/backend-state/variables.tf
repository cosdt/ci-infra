variable "aws_region" {
  description = "The AWS region for backend resources"
  type        = string
}

variable "bucket_state_name" {
  description = "The name prefix for the backend bucket"
  type        = string
  default     = "tfstate"
}

variable "dynamo_table_name" {
  description = "The name prefix for the backend lock table"
  type        = string
  default     = "tfstate-lock"
}

variable "project" {
  description = "Name for the project"
  type        = string
}

variable "environment" {
  description = "Name for the environment"
  type        = string
}
