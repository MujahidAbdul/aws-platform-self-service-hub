provider "aws" {
  region = var.aws_region
}

locals {
  name = "container-${var.environment}"
  common_tags = merge({
    Environment = var.environment
    ManagedBy   = "terraform"
    Template    = "container"
  }, var.tags)
}

# TODO: Add container-specific resources here.
# This template is scaffolded and ready for implementation.
