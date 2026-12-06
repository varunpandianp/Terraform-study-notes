# Terraform – Learning & Hands-on Practice

## Overview

This repository contains my Terraform learning notes, hands-on exercises, AWS infrastructure provisioning tasks, and practical implementations as part of my DevOps and Cloud Engineering journey.

**Objective:** Learn Infrastructure as Code (IaC) and automate AWS infrastructure provisioning using Terraform.

## Technologies & Tools

- Terraform
- AWS
- AWS CLI
- Git & GitHub
- IntelliJ IDEA
- Git Bash
- Windows

## Development Environment Setup

Tools installed and configured:

- IntelliJ IDEA
- AWS CLI
- Git Bash
- Terraform
- AWS credentials and profiles
- Git local and remote repository configuration
- Terraform environment variable configuration

### Verify installations

```bash
terraform version
aws --version
git --version
```

## Terraform Learning Topics

### 1. Terraform Fundamentals

- Introduction to Infrastructure as Code (IaC)
- What is Terraform?
- Why Terraform is used in DevOps
- Terraform architecture and workflow
- Terraform providers
- Terraform resources
- Terraform state file
- Terraform configuration files

### 2. Terraform Commands

| Command | Description |
|---|---|
| `terraform init` | Initialize working directory |
| `terraform fmt` | Format Terraform files |
| `terraform validate` | Validate configuration |
| `terraform plan` | Preview infrastructure changes |
| `terraform apply` | Create or update infrastructure |
| `terraform destroy` | Destroy managed infrastructure |
| `terraform show` | Display current state |
| `terraform state list` | List resources in state |
| `terraform output` | Display output values |

### 3. Terraform Variables

- Input variables
- Variable declarations
- Default values
- Variable types
- Referencing variables using `var`
- `variables.tf`
- `terraform.tfvars`
- Passing values to Terraform resources

Example:

```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
```

Usage:

```hcl
instance_type = var.instance_type
```

### 4. AWS EC2 Provisioning

- Creating EC2 instances using Terraform
- Configuring AMI
- Configuring instance types
- Using existing AWS key pairs
- Configuring security groups
- Assigning availability zones
- Adding resource tags

### 5. AWS EBS Volume Attachment

- Creating additional EBS volumes
- Configuring volume size and type
- Attaching EBS volumes to EC2
- Understanding availability zone requirements
- Referencing resource IDs dynamically

Example:

```hcl
resource "aws_volume_attachment" "attach" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.extra.id
  instance_id = aws_instance.webserver.id
}
```

### 6. AWS S3 Bucket

- Creating S3 buckets using Terraform
- Understanding globally unique bucket names
- Using the Random provider for unique names
- Enabling S3 bucket versioning
- Configuring S3 lifecycle rules
- Managing bucket tags

### 7. Terraform Modules

Topics to learn and practice:

- Introduction to modules
- Root module and child module
- Creating reusable modules
- Passing variables to modules
- Module outputs
- Creating Dev and Prod environments

## Hands-on Practice

| Class | Practical | Status |
|---|---|---|
| Class 01 | AWS EC2 creation | Practiced |
| Class 02 | EBS volume creation and attachment | Practiced |
| Class 03 | Terraform variables | Practiced |
| Class 04 | S3 bucket, versioning and lifecycle | Practiced |
| Class 05 | Terraform modules | Learning next |
| Class 06 | Dev and Prod environments | Upcoming |

## Terraform Project Structure

```text
terraform-tasks/
│
├── Class-01-ec2/
│   ├── ec2.tf
│   └── provider.tf
│
├── Class-02-volume-attach/
│   ├── ec2.tf
│   ├── ebsvoulme.tf
│   ├── attach.tf
│   └── provider.tf
│
├── Class-03-variables/
│   ├── ec2.tf
│   ├── variables.tf
│   └── provider.tf
│
├── Class-04-s3-bucket/
│   ├── s3bucket.tf
│   ├── provider.tf
│   └── terraform.tfvars
│
└── README.md
```

## Important Terraform Concepts

### Terraform State

Terraform uses `terraform.tfstate` to track infrastructure resources managed by Terraform.

Important commands:

```bash
terraform state list
terraform state show aws_instance.webserver
terraform show
```

**Important:** Never commit Terraform state files, backup state files, or sensitive credentials to GitHub.

### AWS Profile Configuration

Configure which AWS CLI profile Terraform should use:

```bash
export AWS_PROFILE=dev
```

Verify AWS identity:

```bash
aws sts get-caller-identity
```

### Resource Referencing

Terraform allows one resource to reference another resource dynamically.

Example:

```hcl
aws_ebs_volume.extra.id
aws_instance.webserver.id
```

This avoids manually hardcoding AWS resource IDs.

## Terraform Workflow

```text
Write Terraform Configuration
          |
          v
     terraform init
          |
          v
     terraform fmt
          |
          v
   terraform validate
          |
          v
     terraform plan
          |
          v
     terraform apply
          |
          v
 Infrastructure Created
          |
          v
    terraform destroy
```

## Learning Goals

- Automate AWS infrastructure provisioning.
- Understand Terraform configuration and state management.
- Create reusable Terraform modules.
- Manage multiple environments such as Dev and Prod.
- Integrate Terraform with GitHub and CI/CD pipelines.
- Follow Infrastructure as Code best practices.
- Develop production-oriented DevOps skills.

## Repository Purpose

This repository serves as my Terraform learning journal, containing practical exercises, configuration files, troubleshooting notes, and AWS infrastructure automation projects.

**Learning by doing – Building practical DevOps and Cloud Engineering skills.**