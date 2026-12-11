# Terraform Data Blocks (Data Sources) – Complete Notes

## 1. What is a Data Block in Terraform?

A Terraform data block is used to retrieve information about existing infrastructure or external data sources.

It allows Terraform to read information from AWS without creating or managing that resource.

**Simple example:**

Suppose your AWS account already has a VPC.

You want to create an EC2 instance inside that existing VPC.

Instead of creating another VPC using a resource block, you can use a data block to retrieve the existing VPC ID.

### Syntax

```hcl
data "DATA_SOURCE_TYPE" "LOCAL_NAME" {
  # Filters or arguments
}
```

Example:

```hcl
data "aws_vpc" "existing_vpc" {
  default = true
}
```

Explanation:

- `data` – Declares a data source.
- `aws_vpc` – AWS data source type.
- `existing_vpc` – Name we assign to this data source.
- `default = true` – Finds the default VPC.

## 2. Why do we need Data Blocks?

1. Reuse existing AWS infrastructure.
2. Avoid creating duplicate resources.
3. Retrieve existing resource IDs dynamically.
4. Discover AMIs without hardcoding AMI IDs.
5. Retrieve existing VPC and subnet information.
6. Retrieve existing security groups.
7. Discover AWS Availability Zones.
8. Read information from AWS accounts and regions.

### Real-time DevOps example

Imagine your company already has:

- One VPC
- Three public subnets
- Two private subnets
- One security group

Your responsibility is to deploy an EC2 instance.

You don't need to create the VPC and subnets again.

You can retrieve their IDs using Terraform data sources and deploy EC2 inside the existing infrastructure.

---

# 3. Difference Between Resource and Data Blocks

| Resource block | Data block |
|---|---|
| Creates and manages infrastructure | Reads existing information |
| Can create an EC2 instance | Retrieves existing EC2 information |
| Can create a VPC | Retrieves an existing VPC |
| Manages the resource lifecycle | Does not manage the resource lifecycle |
| Uses `resource` keyword | Uses `data` keyword |
| Example: `aws_vpc` | Example: `data.aws_vpc` |

### Resource example

```hcl
resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "my-vpc"
  }
}
```

This creates a new VPC.

### Data source example

```hcl
data "aws_vpc" "existing_vpc" {
  default = true
}
```

This retrieves the default VPC information.

**Remember:**

Resource = Create/manage.

Data = Read/retrieve.

---

# 4. Important Terraform Data Sources – AWS

| Data source | Purpose |
|---|---|
| `aws_vpc` | Retrieve existing VPC |
| `aws_subnet` | Retrieve existing subnet |
| `aws_subnets` | Retrieve multiple subnets |
| `aws_ami` | Retrieve AMI information |
| `aws_security_group` | Retrieve existing security group |
| `aws_security_groups` | Retrieve multiple security groups |
| `aws_availability_zones` | Retrieve available AZs |
| `aws_region` | Retrieve current AWS region |
| `aws_caller_identity` | Retrieve current AWS account identity |
| `aws_instance` | Retrieve existing EC2 instance information |
| `aws_iam_policy` | Retrieve an existing IAM policy |

---

# 5. Practical 1 – Retrieve Existing Default VPC

### Step 1: Create data block

File: `data.tf`

```hcl
data "aws_vpc" "existing_vpc" {
  default = true
}
```

### Step 2: Display VPC information

File: `outputs.tf`

```hcl
output "vpc_id" {
  value = data.aws_vpc.existing_vpc.id
}

output "vpc_cidr" {
  value = data.aws_vpc.existing_vpc.cidr_block
}
```

### Step 3: Execute Terraform

```bash
terraform init
terraform validate
terraform plan
terraform apply
terraform output
```

Expected output will contain information similar to:

```text
vpc_id   = "vpc-0123456789abcdef0"
vpc_cidr = "172.31.0.0/16"
```

The actual values depend on your AWS account.

**Important:** This data source reads the default VPC. It does not create a new VPC.

---

# 6. Practical 2 – Retrieve Existing VPC Using Tags

In real-time projects, companies often have multiple VPCs.

Instead of retrieving the default VPC, you can find an existing VPC using its Name tag.

```hcl
data "aws_vpc" "existing_vpc" {

  filter {
    name   = "tag:Name"
    values = ["production-vpc"]
  }
}
```

Output:

```hcl
output "existing_vpc_id" {
  value = data.aws_vpc.existing_vpc.id
}
```

### Explanation

- `data.aws_vpc` retrieves an existing VPC.
- `filter` applies a search condition.
- `tag:Name` searches using the Name tag.
- `values` specifies the expected tag value.

**Note:** The matching VPC must exist in the selected AWS account and region. Make sure the filter identifies exactly one VPC; otherwise Terraform can return an error.

---

# 7. Practical 3 – Retrieve Existing Subnet

Suppose your company already has a public subnet.

You want to retrieve its subnet ID.

```hcl
data "aws_subnet" "existing_subnet" {

  filter {
    name   = "tag:Name"
    values = ["public-subnet-1"]
  }
}
```

Display subnet details:

```hcl
output "subnet_id" {
  value = data.aws_subnet.existing_subnet.id
}

output "subnet_cidr" {
  value = data.aws_subnet.existing_subnet.cidr_block
}

output "subnet_az" {
  value = data.aws_subnet.existing_subnet.availability_zone
}
```

You can use the retrieved subnet ID in an EC2 resource.

---

# 8. Practical 4 – Retrieve Existing Security Group

Suppose a security group already exists in your VPC.

Instead of creating another security group, retrieve its ID.

```hcl
data "aws_security_group" "existing_sg" {

  filter {
    name   = "group-name"
    values = ["web-server-sg"]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.existing_vpc.id]
  }
}
```

Output:

```hcl
output "security_group_id" {
  value = data.aws_security_group.existing_sg.id
}
```

You can use this security group in an EC2 instance.

---

# 9. Practical 5 – Retrieve Latest Amazon Linux AMI

This is one of the most important Terraform data source use cases.

Normally, we pass an AMI ID through variables:

```hcl
ami_id = "ami-xxxxxxxx"
```

But AMI IDs differ between AWS regions and can change over time.

Instead, we can retrieve an AMI dynamically.

### Data block

```hcl
data "aws_ami" "amazon_linux" {

  most_recent = true

  owners = ["amazon"]

  filter {
    name = "name"

    values = [
      "al2023-ami-2023.*-x86_64"
    ]
  }

  filter {
    name = "architecture"

    values = ["x86_64"]
  }
}
```

### Create EC2 using the retrieved AMI

```hcl
resource "aws_instance" "web" {

  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  tags = {
    Name = "data-source-ec2"
  }
}
```

### Output AMI information

```hcl
output "ami_id" {
  value = data.aws_ami.amazon_linux.id
}

output "ami_name" {
  value = data.aws_ami.amazon_linux.name
}
```

**Explanation:**

- `most_recent = true` selects the most recently created matching image.
- `owners = ["amazon"]` restricts the image owner to Amazon.
- `filter` restricts the AMI search.
- `data.aws_ami.amazon_linux.id` retrieves the selected AMI ID.

The image name pattern is illustrative. Verify the available AMI names and architecture in your chosen region.

**Production consideration:** Dynamically selecting the latest AMI can change the image used by future deployments. For controlled production releases, consider pinning a tested AMI ID or using an approved image pipeline.

---

# 10. Practical 6 – Retrieve AWS Availability Zones

Instead of hardcoding Availability Zones, retrieve them dynamically.

```hcl
data "aws_availability_zones" "available" {
  state = "available"
}
```

Display the AZs:

```hcl
output "available_azs" {
  value = data.aws_availability_zones.available.names
}
```

Use the AZs in subnet creation:

```hcl
resource "aws_subnet" "public" {

  count = 2

  vpc_id = data.aws_vpc.existing_vpc.id

  cidr_block = "10.0.${count.index + 1}.0/24"

  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name = "public-subnet-${count.index + 1}"
  }
}
```

This example assumes the existing VPC has a compatible CIDR range and at least two available AZs.

---

# 11. Practical 7 – Retrieve AWS Account Information

Terraform can retrieve information about the AWS account currently being used.

```hcl
data "aws_caller_identity" "current" {}
```

Output:

```hcl
output "account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "user_arn" {
  value = data.aws_caller_identity.current.arn
}
```

Example output:

```text
account_id = "123456789012"
user_arn   = "arn:aws:iam::123456789012:user/devops-user"
```

The actual identity may be an IAM role or assumed-role ARN rather than an IAM user.

**Real-world use:** Verify which AWS account Terraform is operating in, especially when working with multiple accounts.

---

# 12. Complete Real-Time Example – Launch EC2 in Existing VPC

### Scenario

Your company already has:

- VPC
- Public subnet
- Security group

You need to launch a new EC2 instance inside that existing infrastructure.

### Step 1: Retrieve existing VPC

```hcl
data "aws_vpc" "existing_vpc" {
  default = true
}
```

### Step 2: Retrieve existing subnet

```hcl
data "aws_subnet" "existing_subnet" {

  filter {
    name   = "tag:Name"
    values = ["public-subnet-1"]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.existing_vpc.id]
  }
}
```

### Step 3: Retrieve existing security group

```hcl
data "aws_security_group" "existing_sg" {

  filter {
    name   = "group-name"
    values = ["web-server-sg"]
  }

  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.existing_vpc.id]
  }
}
```

### Step 4: Retrieve Amazon Linux AMI

```hcl
data "aws_ami" "amazon_linux" {

  most_recent = true

  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
```

### Step 5: Create EC2 instance

```hcl
resource "aws_instance" "web" {

  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  subnet_id = data.aws_subnet.existing_subnet.id

  vpc_security_group_ids = [
    data.aws_security_group.existing_sg.id
  ]

  tags = {
    Name = "existing-vpc-web-server"
  }
}
```

### Step 6: Output EC2 information

```hcl
output "instance_id" {
  value = aws_instance.web.id
}

output "public_ip" {
  value = aws_instance.web.public_ip
}

output "vpc_id" {
  value = data.aws_vpc.existing_vpc.id
}
```

### Execution commands

```bash
terraform init

terraform fmt

terraform validate

terraform plan

terraform apply

terraform output
```

**Important:** This example creates an EC2 instance, but the data blocks only retrieve existing infrastructure. The selected subnet must be suitable for the intended connectivity, and the existing security group must permit the required traffic. A public IP alone does not guarantee internet access.

---

# 13. How Data Blocks Work Internally

The general workflow:

1. Terraform reads the data block.
2. Terraform identifies the requested AWS data source.
3. AWS provider sends a read request to AWS APIs.
4. AWS returns the matching information.
5. Terraform makes the returned attributes available to the configuration.
6. Resources can use those attributes.

Example:

```hcl
data "aws_vpc" "existing_vpc" {
  default = true
}
```

Reference the returned VPC ID:

```hcl
data.aws_vpc.existing_vpc.id
```

Reference its CIDR:

```hcl
data.aws_vpc.existing_vpc.cidr_block
```

**Remember:** Data source results are commonly read during planning. If their inputs depend on resources being created in the same apply, Terraform may defer the read until apply.

---

# 14. Common Terraform Data Source Errors

| Error | Possible reason |
|---|---|
| No matching VPC found | Wrong VPC filter or region |
| No matching subnet found | Incorrect subnet Name tag |
| Multiple matching resources | Filter is not specific enough |
| No matching AMI found | Incorrect AMI name, owner or architecture |
| AccessDenied | AWS identity lacks permission to read the resource |
| Invalid filter | Incorrect filter name or value |

### Troubleshooting commands

```bash
terraform validate

terraform plan

terraform console
```

Example Terraform console expression:

```hcl
data.aws_vpc.existing_vpc.id
```

The console can inspect expressions against the initialized configuration and available state.

---

# 15. Important Interview Questions

**Q1. What is a Terraform data block?**

A data block retrieves information about existing infrastructure or external data sources without managing their lifecycle.

**Q2. What is the difference between resource and data?**

A resource creates and manages infrastructure, whereas a data source reads existing information.

**Q3. Can we create an EC2 instance using a data block?**

No. A data source reads existing EC2 information. To create an EC2 instance, use the `aws_instance` resource.

**Q4. Can we use a data block to retrieve an existing VPC ID?**

Yes. Use the `aws_vpc` data source.

**Q5. What is the use of aws_ami data source?**

It discovers AMI information dynamically so we can use the selected AMI ID when creating EC2 instances.

**Q6. Can data blocks retrieve resources from another AWS account?**

Yes, when the AWS provider is configured with the appropriate credentials or role access.

**Q7. Does a data block destroy an existing resource?**

No. It only reads information and does not manage the resource lifecycle.

**Q8. Can we use data source outputs in resource blocks?**

Yes. For example:

```hcl
ami = data.aws_ami.amazon_linux.id
```

**Q9. What is the difference between aws_vpc and data.aws_vpc?**

`aws_vpc` is the resource type used to create and manage a VPC. `data.aws_vpc` is the data source used to retrieve an existing VPC.

**Q10. Does Terraform always read a data source during plan?**

Not always. If the data source depends on values that are unknown until apply, Terraform may defer the read until apply.

---

# 16. Practical Assignment

Try these tasks yourself:

- [ ] Retrieve the default VPC using a data block.
- [ ] Display its VPC ID and CIDR.
- [ ] Retrieve an existing subnet using a Name tag.
- [ ] Retrieve an existing security group.
- [ ] Retrieve the latest matching Amazon Linux AMI.
- [ ] Create an EC2 instance using the retrieved AMI.
- [ ] Launch EC2 inside the retrieved subnet.
- [ ] Attach the retrieved security group.
- [ ] Retrieve AWS account ID using `aws_caller_identity`.
- [ ] Retrieve available Availability Zones.

---

# 17. Final Revision

| Terraform concept | Purpose |
|---|---|
| Resource block | Creates and manages infrastructure |
| Data block | Reads existing infrastructure |
| `data.aws_vpc` | Retrieves VPC information |
| `data.aws_subnet` | Retrieves subnet information |
| `data.aws_ami` | Retrieves AMI information |
| `data.aws_security_group` | Retrieves security group information |
| `data.aws_availability_zones` | Retrieves available AZs |
| `data.aws_caller_identity` | Retrieves AWS account identity |
| `data.aws_instance` | Retrieves existing EC2 information |

## Key Takeaway

**Resource blocks create infrastructure. Data blocks discover and retrieve infrastructure.**

In real-world DevOps projects, we commonly combine both:

- Data sources discover existing infrastructure.
- Resource blocks create new infrastructure using the discovered information.

This allows teams to reuse shared AWS infrastructure instead of creating duplicate resources.