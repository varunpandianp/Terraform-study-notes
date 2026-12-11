# Terraform Functions, Variables and AWS VPC – Practical Notes

## 1. What are Terraform Functions?

Terraform functions are built-in operations that help us process, transform, calculate, and manipulate values in Terraform configuration.

Instead of manually entering every value, we can use functions to calculate values dynamically.

### Why do we need Terraform functions?

1. Reduce repetitive code.
2. Dynamically calculate values.
3. Work with lists, maps, strings and numbers.
4. Create multiple AWS resources.
5. Select values from variables.
6. Make infrastructure configuration flexible.

### Common Terraform functions

| Function | Purpose | Example |
|---|---|---|
| `length()` | Returns the number of elements | `length(var.subnets)` |
| `element()` | Returns an element from a list | `element(var.azs, 0)` |
| `lookup()` | Gets a value from a map | `lookup(var.tags, "Name", "default")` |
| `join()` | Combines strings from a list | `join("-", var.names)` |
| `split()` | Splits a string into a list | `split(",", var.names)` |
| `upper()` | Converts text to uppercase | `upper("dev")` |
| `lower()` | Converts text to lowercase | `lower("PROD")` |
| `toset()` | Converts a value into a set | `toset(var.azs)` |
| `tolist()` | Converts a value into a list | `tolist(var.azs)` |
| `cidrsubnet()` | Calculates a subnet CIDR from a larger CIDR | `cidrsubnet("10.0.0.0/16", 8, 1)` |
| `file()` | Reads a local file | `file("userdata.sh")` |
| `filebase64()` | Reads a file and encodes it in Base64 | `filebase64("userdata.sh")` |

---

## 2. Understanding length() Function

The `length()` function returns the number of elements in a list, map, string, or other supported value.

Example:

```hcl
variable "subnets_cidr" {
  default = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]
}
```

Using the function:

```hcl
length(var.subnets_cidr)
```

Output:

```text
3
```

**Real-world use:** When creating multiple subnets, we can use `length()` to determine how many subnet resources Terraform needs to create.

---

## 3. Understanding element() Function

The `element()` function retrieves an element from a list using its index.

Example:

```hcl
variable "azs" {
  default = [
    "ap-south-1a",
    "ap-south-1b",
    "ap-south-1c"
  ]
}
```

Usage:

```hcl
element(var.azs, 0)
```

Output:

```text
ap-south-1a
```

More examples:

```hcl
element(var.azs, 1)
```

Output:

```text
ap-south-1b
```

```hcl
element(var.azs, 2)
```

Output:

```text
ap-south-1c
```

**Important:** List indexes start from zero.

---

## 4. Understanding count Meta-Argument

`count` is a Terraform meta-argument that allows us to create multiple instances of a resource or module.

Example:

```hcl
resource "aws_instance" "web" {
  count         = 2
  ami           = var.ami_id
  instance_type = "t3.micro"
}
```

Terraform creates two EC2 instances:

```text
aws_instance.web[0]
aws_instance.web[1]
```

### What is count.index?

`count.index` represents the index of the current resource instance.

Example:

```hcl
resource "aws_instance" "web" {
  count         = 3
  ami           = var.ami_id
  instance_type = "t3.micro"

  tags = {
    Name = "server-${count.index + 1}"
  }
}
```

Generated names:

```text
server-1
server-2
server-3
```

Remember:

- `count` determines how many resources to create.
- `count.index` identifies the current resource index.
- `length()` calculates how many list elements exist.
- `element()` retrieves a list value.

---

# 5. AWS VPC Practical Using Terraform Functions

## Practical objective

Create the following AWS infrastructure:

1. One VPC.
2. Three public subnets.
3. One Internet Gateway.
4. One public route table.
5. Associate all three public subnets with the public route table.
6. Add a default route to the Internet Gateway.

We will use Terraform variables and functions to create the subnets dynamically.

## 5.1 Project folder structure

```text
terraform-vpc-functions/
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

## 5.2 Configure AWS provider

File: `provider.tf`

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

## 5.3 Declare input variables

File: `variables.tf`

```hcl
variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "vpc_name" {
  description = "VPC name"
  type        = string
}

variable "subnets_cidr" {
  description = "Public subnet CIDR blocks"
  type        = list(string)
}

variable "azs" {
  description = "Availability zones"
  type        = list(string)
}
```

### Why use list(string)?

We need to pass multiple subnet CIDR blocks and Availability Zones.

Example:

```hcl
subnets_cidr = [
  "10.0.1.0/24",
  "10.0.2.0/24",
  "10.0.3.0/24"
]
```

The variable type `list(string)` accepts a list of strings.

## 5.4 Pass variable values

File: `terraform.tfvars`

```hcl
aws_region = "ap-south-1"

vpc_cidr = "10.0.0.0/16"

vpc_name = "terraform-vpc"

subnets_cidr = [
  "10.0.1.0/24",
  "10.0.2.0/24",
  "10.0.3.0/24"
]

azs = [
  "ap-south-1a",
  "ap-south-1b",
  "ap-south-1c"
]
```

## 5.5 Create VPC

File: `vpc.tf`

```hcl
resource "aws_vpc" "terra_vpc" {

  cidr_block = var.vpc_cidr

  tags = {
    Name = var.vpc_name
  }
}
```

Explanation:

- `aws_vpc` is the AWS resource type.
- `terra_vpc` is the Terraform resource name.
- `var.vpc_cidr` retrieves the VPC CIDR from variables.
- `var.vpc_name` retrieves the VPC name.

## 5.6 Create multiple public subnets using functions

File: `subnet.tf`

```hcl
resource "aws_subnet" "public" {

  count = length(var.subnets_cidr)

  vpc_id = aws_vpc.terra_vpc.id

  cidr_block = element(
    var.subnets_cidr,
    count.index
  )

  availability_zone = element(
    var.azs,
    count.index
  )

  map_public_ip_on_launch = true

  tags = {
    Name = "Subnet-Skoda-${count.index + 1}"
  }
}
```

### Understand each line

**1. Count**

```hcl
count = length(var.subnets_cidr)
```

There are three CIDR values in the variable list.

Therefore:

```text
length(var.subnets_cidr) = 3
```

Terraform creates three subnet resources.

**2. VPC ID**

```hcl
vpc_id = aws_vpc.terra_vpc.id
```

This attaches the subnets to the VPC we created.

**3. CIDR block**

```hcl
cidr_block = element(var.subnets_cidr, count.index)
```

Terraform selects the CIDR based on the resource index.

**4. Availability Zone**

```hcl
availability_zone = element(var.azs, count.index)
```

Terraform selects the Availability Zone based on the same index.

**5. Subnet Name**

```hcl
Name = "Subnet-Skoda-${count.index + 1}"
```

The `+ 1` is used because `count.index` starts from zero.

### How Terraform processes the subnet list

| Resource index | CIDR block | Availability Zone | Name |
|---|---|---|---|
| `public[0]` | `10.0.1.0/24` | `ap-south-1a` | Subnet-Skoda-1 |
| `public[1]` | `10.0.2.0/24` | `ap-south-1b` | Subnet-Skoda-2 |
| `public[2]` | `10.0.3.0/24` | `ap-south-1c` | Subnet-Skoda-3 |

**Important:** The CIDR and AZ lists should have matching lengths. The `element()` function can wrap around a list when an index exceeds its length, so it is better to validate the lengths rather than rely on that behaviour.

## 5.7 Create Internet Gateway

File: `igw.tf`

```hcl
resource "aws_internet_gateway" "terra_igw" {

  vpc_id = aws_vpc.terra_vpc.id

  tags = {
    Name = "terra-igw"
  }
}
```

This creates an Internet Gateway and attaches it to our VPC.

## 5.8 Create public route table

File: `route-table.tf`

```hcl
resource "aws_route_table" "public_rt" {

  vpc_id = aws_vpc.terra_vpc.id

  route {
    cidr_block = "0.0.0.0/0"

    gateway_id = aws_internet_gateway.terra_igw.id
  }

  tags = {
    Name = "public-route-table"
  }
}
```

The default route:

```hcl
cidr_block = "0.0.0.0/0"
```

Means traffic for destinations not matched by a more specific route is directed to the Internet Gateway.

## 5.9 Associate all public subnets with route table

Add this resource to `route-table.tf`:

```hcl
resource "aws_route_table_association" "public_association" {

  count = length(var.subnets_cidr)

  subnet_id = element(
    aws_subnet.public[*].id,
    count.index
  )

  route_table_id = aws_route_table.public_rt.id
}
```

Explanation:

- `aws_subnet.public[*].id` collects all public subnet IDs.
- `length(var.subnets_cidr)` creates three associations.
- `element()` selects the matching subnet ID.
- Each subnet is associated with the same public route table.

The `[*]` expression is called a splat expression. It collects the IDs of all instances created by the counted subnet resource.

## 5.10 Create Terraform outputs

File: `outputs.tf`

```hcl
output "vpc_id" {
  value = aws_vpc.terra_vpc.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.terra_igw.id
}

output "public_route_table_id" {
  value = aws_route_table.public_rt.id
}
```

These outputs display the IDs of the resources created by Terraform.

---

# 6. Terraform Execution Lifecycle

Run these commands from the project root directory.

### Step 1: Initialize Terraform

```bash
terraform init
```

Downloads the AWS provider and initializes the working directory.

### Step 2: Format Terraform files

```bash
terraform fmt -recursive
```

Formats all Terraform files in the project and subdirectories.

### Step 3: Validate configuration

```bash
terraform validate
```

Checks Terraform configuration syntax and consistency.

### Step 4: Generate execution plan

```bash
terraform plan
```

Displays the resources Terraform plans to create.

Expected resources:

```text
aws_vpc.terra_vpc
aws_subnet.public[0]
aws_subnet.public[1]
aws_subnet.public[2]
aws_internet_gateway.terra_igw
aws_route_table.public_rt
aws_route_table_association.public_association[0]
aws_route_table_association.public_association[1]
aws_route_table_association.public_association[2]
```

### Step 5: Apply infrastructure

```bash
terraform apply
```

Review the plan and confirm with `yes`.

### Step 6: View outputs

```bash
terraform output
```

### Step 7: Destroy infrastructure

```bash
terraform destroy
```

Review the destruction plan before confirming.

---

# 7. Important AWS Networking Concepts

## What makes a subnet public?

A subnet is considered public when its associated route table has a route to an Internet Gateway.

For IPv4 internet connectivity, an instance also needs a public IPv4 address or Elastic IP and suitable security group and network ACL rules.

In our example:

```text
Internet
   |
Internet Gateway
   |
Public Route Table
   |
   ├── Public Subnet 1
   ├── Public Subnet 2
   └── Public Subnet 3
```

`map_public_ip_on_launch = true` requests automatic public IPv4 assignment for newly launched instances in those subnets, where supported by the subnet and account configuration.

**Important:** We have created only public subnets in this practical. No private subnets or NAT Gateway are included.

---

# 8. Additional Terraform Function Examples

### Example 1: lookup()

Get a value from a map.

```hcl
variable "environment_tags" {
  default = {
    dev  = "development"
    prod = "production"
  }
}

output "environment_name" {
  value = lookup(
    var.environment_tags,
    "dev",
    "unknown"
  )
}
```

Output:

```text
development
```

### Example 2: upper()

Convert a string to uppercase.

```hcl
output "environment" {
  value = upper("production")
}
```

Output:

```text
PRODUCTION
```

### Example 3: join()

Combine multiple strings.

```hcl
variable "names" {
  default = ["dev", "web", "server"]
}

output "server_name" {
  value = join("-", var.names)
}
```

Output:

```text
dev-web-server
```

### Example 4: cidrsubnet()

Calculate a smaller subnet CIDR from a larger CIDR.

```hcl
output "subnet_cidr" {
  value = cidrsubnet("10.0.0.0/16", 8, 1)
}
```

Output:

```text
10.0.1.0/24
```

Explanation:

- `10.0.0.0/16` is the parent VPC CIDR.
- `8` is the number of additional prefix bits.
- `1` is the subnet number.

This function is useful when dynamically calculating subnet CIDR blocks.

---

# 9. Common Interview Questions

**Q1. What are Terraform functions?**

Terraform functions are built-in operations used to manipulate values, calculate results, and process data in Terraform configuration.

**Q2. What is the use of length()?**

It returns the number of elements in a list, map, or string.

**Q3. What is the use of element()?**

It retrieves an element from a list using an index.

**Q4. What is count in Terraform?**

`count` is a meta-argument used to create multiple instances of a resource or module.

**Q5. What is count.index?**

It returns the index of the current resource instance, starting from zero.

**Q6. What is the difference between count and length()?**

`count` controls how many resource instances Terraform creates. `length()` calculates the number of elements in a collection.

**Q7. What is cidrsubnet()?**

It calculates a subnet CIDR block from a parent network CIDR.

**Q8. Why do we use element() with count.index?**

To select a different list value for each resource instance.

**Q9. What is the purpose of map_public_ip_on_launch?**

It enables automatic public IPv4 address assignment for newly launched instances in a subnet, subject to AWS configuration.

**Q10. What makes a subnet public?**

A route table associated with the subnet has a route to an Internet Gateway.

---

# 10. Practical Assignment

Try these tasks yourself without copying the previous configuration.

- [ ] Create a VPC with CIDR `10.0.0.0/16`.
- [ ] Create three public subnets using `count`.
- [ ] Use `length()` to determine the number of subnets.
- [ ] Use `element()` to select CIDR blocks.
- [ ] Use `element()` to select Availability Zones.
- [ ] Use `count.index + 1` to generate subnet names.
- [ ] Create an Internet Gateway.
- [ ] Create a public route table.
- [ ] Add a default route to the Internet Gateway.
- [ ] Associate all public subnets with the route table.
- [ ] Display VPC and subnet IDs using outputs.
- [ ] Verify the resources in the AWS console.
- [ ] Destroy the infrastructure after practice.

## Final Revision

| Concept | Remember |
|---|---|
| Function | Performs an operation on values |
| `length()` | Counts list elements |
| `element()` | Selects a list element |
| `count` | Creates multiple resources |
| `count.index` | Current resource index |
| `lookup()` | Retrieves a map value |
| `join()` | Combines strings |
| `upper()` | Converts text to uppercase |
| `cidrsubnet()` | Calculates subnet CIDR |
| `[*]` | Collects values from multiple resource instances |

**Key takeaway:** Terraform functions help us create dynamic infrastructure. By combining `count`, `length()`, `element()`, and input variables, we can create multiple AWS subnets without writing separate resource blocks for every subnet.