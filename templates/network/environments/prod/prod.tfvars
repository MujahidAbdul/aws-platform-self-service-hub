environment          = "prod"
vpc_cidr             = "10.2.0.0/16"
public_subnet_cidrs  = ["10.2.1.0/24", "10.2.2.0/24", "10.2.3.0/24"]
private_subnet_cidrs = ["10.2.10.0/24", "10.2.11.0/24", "10.2.12.0/24"]
single_nat_gateway   = false  # one NAT per AZ for HA in prod
tags = {
  CostCentre = "platform-prod"
}
