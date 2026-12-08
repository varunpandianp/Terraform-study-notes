## 7. Terraform VPC Practical

### Practical objective

Create:

1. VPC.
2. Public subnet.
3. Private subnet.
4. Internet Gateway.
5. Public route table.
6. Public route to Internet Gateway.
7. Public route table association.
8. Private route table.
9. Private route table association.

### Project structure

```text
terraform-vpc-practical/
│
├── provider.tf
├── variables.tf
├── terraform.tfvars
├── vpc.tf
├── subnet.tf
├── igw.tf
├── route-table.tf
└── outputs.tf
```

### 7.1 provider.tf

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
```

### 7.2 variables.tf

```hcl
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "VPC CIDR range"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet CIDR"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "Private subnet CIDR"
  type        = string
  default     = "10.0.2.0/24"
}

variable "availability_zone" {
  description = "Availability Zone"
  type        = string
  default     = "us-west-2a"
}
```

### 7.3 terraform.tfvars

```hcl
aws_region          = "us-west-2"
vpc_cidr            = "10.0.0.0/16"
public_subnet_cidr  = "10.0.1.0/24"
private_subnet_cidr = "10.0.2.0/24"
availability_zone   = "us-west-2a"
```

### 7.4 Create VPC – vpc.tf

```hcl
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "terraform-vpc"
  }
}
```

Explanation:

- `cidr_block`: Defines the VPC IPv4 range.
- `enable_dns_support`: Enables DNS resolution.
- `enable_dns_hostnames`: Enables DNS hostnames for supported instances.

### 7.5 Create Subnets – subnet.tf

Public subnet:

```hcl
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }
}
```

Private subnet:

```hcl
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = var.availability_zone

  tags = {
    Name = "private-subnet"
  }
}
```

Explanation:

- Public subnet: Instances can receive public IPv4 addresses automatically when launched, if applicable.
- Private subnet: Does not automatically assign public IPv4 addresses.

**Important:** A subnet is not made public merely by enabling public IP assignment. Its route table must also have a route to an Internet Gateway.

### 7.6 Create Internet Gateway – igw.tf

```hcl
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "terraform-igw"
  }
}
```

Purpose:

An Internet Gateway provides a path for internet communication for eligible resources in a VPC.

It must be attached to the VPC.

### 7.7 Create Route Tables – route-table.tf

Public route table:

```hcl
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-route-table"
  }
}
```

Associate public subnet:

```hcl
resource "aws_route_table_association" "public_association" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public_rt.id
}
```

Private route table:

```hcl
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "private-route-table"
  }
}
```

Associate private subnet:

```hcl
resource "aws_route_table_association" "private_association" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private_rt.id
}
```

The private route table has the automatically available local VPC route. It does not have a default route to the Internet Gateway.

### 7.8 outputs.tf

```hcl
output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "private_subnet_id" {
  value = aws_subnet.private.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.igw.id
}

output "public_route_table_id" {
  value = aws_route_table.public_rt.id
}

output "private_route_table_id" {
  value = aws_route_table.private_rt.id
}
```

---

## 8. VPC Practical – Terraform Lifecycle

Run these commands from the VPC project directory.

Initialize:

```bash
terraform init
```

Format:

```bash
terraform fmt
```

Validate:

```bash
terraform validate
```

Preview:

```bash
terraform plan
```

Create infrastructure:

```bash
terraform apply
```

View outputs:

```bash
terraform output
```

List resources:

```bash
terraform state list
```

Destroy infrastructure:

```bash
terraform destroy
```

---

## 9. VPC Networking – Important Concepts

### Public subnet

A subnet with a route to an Internet Gateway can be public.

For an EC2 instance to communicate directly with the internet over IPv4, it generally needs:

- A public IPv4 address or Elastic IP.
- A route to the Internet Gateway.
- Suitable security group rules.
- Suitable network ACL rules.

### Private subnet

A subnet without a direct route to an Internet Gateway is private.

It can communicate within the VPC using the local route.

If private instances need outbound internet connectivity, a NAT Gateway can be configured in a public subnet, with a default route in the private route table pointing to the NAT Gateway.

### Route table comparison

| Feature | Public RT | Private RT |
|---|---|---|
| Local route | Yes | Yes |
| `0.0.0.0/0` to IGW | Yes | No |
| Direct internet route | Yes | No |
| NAT route | Optional | Optional |
| Associated subnet | Public | Private |

---
