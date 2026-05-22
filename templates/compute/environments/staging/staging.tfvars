environment     = "staging"
service_name    = "myapp"
container_image = "nginx:latest"
container_port  = 8080
cpu             = 256
memory          = 512
desired_count   = 1
enable_autoscaling = false
min_capacity    = 1
max_capacity    = 4

# These come from the network template outputs — update after network deploy
vpc_id             = "vpc-00000000000000000"
private_subnet_ids = ["subnet-00000000000000000", "subnet-00000000000000001"]
public_subnet_ids  = ["subnet-00000000000000002", "subnet-00000000000000003"]

tags = {
  CostCentre = "platform-staging"
}
