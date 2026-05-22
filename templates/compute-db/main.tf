provider "aws" {
  region = var.aws_region
}

locals {
  name = "compute-db-${var.environment}"
  common_tags = merge({
    Environment = var.environment
    ManagedBy   = "terraform"
    Template    = "compute-db"
  }, var.tags)
}

# TODO: Add compute-db-specific resources here.
# This template is scaffolded and ready for implementation.
