variable "environment" {
  description = "Deployment environment (dev, staging, prod)."
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  description = "AWS region."
  type        = string
  default     = "eu-west-2"
}

variable "service_name" {
  description = "Short name for the ECS service. Used as a name prefix."
  type        = string
}

variable "container_image" {
  description = "Docker image URI including tag (e.g. 123456789012.dkr.ecr.eu-west-2.amazonaws.com/myapp:1.0.0)."
  type        = string
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "Fargate task CPU units (256, 512, 1024, 2048, 4096)."
  type        = number
  default     = 256
}

variable "memory" {
  description = "Fargate task memory in MiB."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Desired number of running tasks."
  type        = number
  default     = 2
}

variable "vpc_id" {
  description = "ID of the VPC to deploy into (output from network template)."
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for the ECS service."
  type        = list(string)
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs for the ALB."
  type        = list(string)
}

variable "enable_autoscaling" {
  description = "Whether to enable CPU/memory target tracking autoscaling."
  type        = bool
  default     = true
}

variable "min_capacity" {
  description = "Minimum task count for autoscaling."
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum task count for autoscaling."
  type        = number
  default     = 4
}

variable "tags" {
  description = "Additional tags to apply to all resources."
  type        = map(string)
  default     = {}
}
