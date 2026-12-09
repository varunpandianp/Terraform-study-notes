resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "terraform-igw"
  }
}

# Purpose:
#
# An Internet Gateway provides a path for internet communication for eligible resources in a VPC.
#
# It must be attached to the VPC.