#########
# General data configuration
# Get the current public ip-address

# Create random suffix
resource "random_string" "suffix" {
  length  = 4
  special = false
  upper = false
}

# Data object to get the current selected region
data "aws_region" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}
