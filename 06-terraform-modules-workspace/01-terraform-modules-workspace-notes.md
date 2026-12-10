# Terraform Modules and Workspaces – Complete Notes

## 1. Terraform Modules

### 1.1 What is a Terraform Module?

A Terraform module is a collection of Terraform configuration files (`.tf`) grouped together to create and manage infrastructure.

A module acts as a reusable blueprint for creating infrastructure.

Instead of writing the same infrastructure code repeatedly, we create a module once and reuse it by passing different input values.

**Example:**

Suppose a company needs three environments:

- Development
- QA
- Production

Each environment needs:
- VPC
- Public subnet
- Private subnet
- Internet Gateway
- Route tables
- Security groups
- EC2 instances

Instead of writing the same code three times, we create reusable Terraform modules and call them for each environment.

### 1.2 Why do we need Terraform Modules?

1. **Code reusability:** Write infrastructure code once and reuse it.
2. **Avoid duplication:** No need to write the same resources repeatedly.
3. **Easy maintenance:** Update the module code instead of modifying multiple copies.
4. **Standardization:** Maintain the same infrastructure design across environments.
5. **Scalability:** Easily create infrastructure for multiple environments.
6. **Organization:** Divide large Terraform configurations into smaller components.
7. **Team collaboration:** Different teams can maintain separate modules.

### 1.3 Types of Terraform Modules

| Module | Explanation |
|---|---|
| Root module | The main Terraform working directory where commands are executed. |
| Child module | A module called by another module. |
| Local module | A module stored in the local project directory. |
| Remote module | A module downloaded from Terraform Registry, Git, or another supported source. |

**Important:** Root and child describe a module's position in the module hierarchy. Local and remote describe where the module source is obtained.

### 1.4 Terraform Module Folder Structure

Example:

```text
terraform-project/
│
├── provider.tf
├── main.tf
├── variables.tf
├── outputs.tf
│
└── modules/
    │
    ├── vpc/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    ├── ec2/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    └── security-group/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

**Explanation:**

- Root `main.tf`: Calls the child modules.
- Root `provider.tf`: Configures the AWS provider.
- `modules/vpc`: Contains VPC-related resources.
- `modules/ec2`: Contains EC2-related resources.
- `modules/security-group`: Contains security group resources.
- Module `variables.tf`: Defines input variables.
- Module `outputs.tf`: Exposes useful resource information.

### 1.5 How Does a Module Work?

A module commonly uses three concepts:

**Input variables → Resources → Outputs**

1. Root module passes input values to the child module.
2. Child module uses those values to create AWS resources.
3. Child module exposes resource information through outputs.
4. Root module can use those outputs.

### 1.6 Practical: Create a Reusable AWS VPC Module

#### Step 1: Create the module directory

```bash
mkdir -p modules/vpc
```

#### Step 2: Create VPC resource

File: `modules/vpc/main.tf`

```hcl
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = var.vpc_name
  }
}
```

#### Step 3: Declare input variables

File: `modules/vpc/variables.tf`

```hcl
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}
```

#### Step 4: Create module outputs

File: `modules/vpc/outputs.tf`

```hcl
output "vpc_id" {
  description = "Created VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  value = aws_vpc.main.cidr_block
}
```

#### Step 5: Configure AWS provider in root module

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
  region = "ap-south-1"
}
```

#### Step 6: Call the VPC module

File: Root `main.tf`

```hcl
module "dev_vpc" {
  source = "./modules/vpc"

  vpc_cidr = "10.0.0.0/16"
  vpc_name = "dev-vpc"
}

module "prod_vpc" {
  source = "./modules/vpc"

  vpc_cidr = "10.1.0.0/16"
  vpc_name = "prod-vpc"
}
```

Here, the same VPC module is called twice with different values.

#### Step 7: Access module outputs

File: Root `outputs.tf`

```hcl
output "dev_vpc_id" {
  value = module.dev_vpc.vpc_id
}

output "prod_vpc_id" {
  value = module.prod_vpc.vpc_id
}
```

#### Step 8: Terraform lifecycle

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply
terraform output
```

To destroy the resources created by this configuration:

```bash
terraform destroy
```

**Note:** The example creates two VPCs in the same AWS account and region. For a production design, use appropriate networking, access controls, state separation, and environment-specific configuration.

### 1.7 How to Use a Remote Module?

Terraform modules can also be downloaded from the Terraform Registry.

Example:

```hcl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.21.0"

  name = "production-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["ap-south-1a", "ap-south-1b"]
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets = ["10.0.11.0/24", "10.0.12.0/24"]
}
```

This is an illustrative Registry module configuration. Check the selected version's documentation for required arguments and compatibility before applying it.

Terraform downloads the module when you run:

```bash
terraform init
```

### 1.8 Module Source Types

| Source | Example |
|---|---|
| Local directory | `./modules/vpc` |
| Parent directory | `../modules/vpc` |
| Terraform Registry | `terraform-aws-modules/vpc/aws` |
| Git repository | `git::https://github.com/example/terraform-vpc.git` |

### 1.9 Important Module Concepts

**Input variables**

Pass information into a module.

```hcl
vpc_cidr = "10.0.0.0/16"
```

**Outputs**

Return information from a module.

```hcl
module.dev_vpc.vpc_id
```

**Module source**

Specifies where Terraform should find the module.

```hcl
source = "./modules/vpc"
```

**Module version**

Used to select a version of a Registry module or a versioned Git source.

```hcl
version = "5.21.0"
```

The `version` argument is supported for Registry modules, not arbitrary local module paths.

### 1.10 Real-Time Use Cases of Modules

| Module | Real-world use |
|---|---|
| VPC module | Create standard network infrastructure |
| EC2 module | Create application servers |
| RDS module | Create database infrastructure |
| Security group module | Apply standard security rules |
| ALB module | Create application load balancers |
| EKS module | Provision Kubernetes clusters |
| S3 module | Create storage buckets |

**Real-time DevOps example:**

A platform engineering team develops standard VPC and EC2 modules. Application teams call those modules with their own CIDR blocks, instance types, and environment values.

This avoids every application team creating infrastructure differently.

---

# 2. Terraform Workspaces

## 2.1 What is a Terraform Workspace?

A Terraform workspace allows you to maintain multiple separate Terraform state instances for the same Terraform configuration.

In simple terms, workspaces allow you to use the same Terraform code while maintaining separate state files.

**Example:**

You have one Terraform configuration to create an EC2 instance.

You want to manage:

- Development
- QA
- Production

You can create separate workspaces and use the same Terraform code with different input values.

### 2.2 Why Do We Need Workspaces?

1. Maintain separate state for different environments.
2. Reuse the same Terraform configuration.
3. Avoid creating separate copies of identical code.
4. Test infrastructure changes in an isolated state.
5. Manage different deployments from one Terraform root configuration.

### 2.3 Default Workspace

Whenever you initialize a new Terraform working directory, Terraform automatically creates a workspace named:

```text
default
```

Check the current workspace:

```bash
terraform workspace show
```

List available workspaces:

```bash
terraform workspace list
```

### 2.4 Terraform Workspace Commands

| Command | Purpose |
|---|---|
| `terraform workspace list` | Lists all workspaces |
| `terraform workspace show` | Displays current workspace |
| `terraform workspace new dev` | Creates a new workspace |
| `terraform workspace select dev` | Switches to an existing workspace |
| `terraform workspace delete dev` | Deletes an existing workspace |

### 2.5 Practical: Create Dev, QA and Production Workspaces

#### Step 1: Create Terraform configuration

File: `main.tf`

```hcl
resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name        = "${terraform.workspace}-server"
    Environment = terraform.workspace
  }
}
```

File: `variables.tf`

```hcl
variable "ami_id" {
  description = "AMI ID for EC2"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}
```

File: `terraform.tfvars`

```hcl
ami_id = "ami-xxxxxxxx"
```

Replace the example AMI with a valid AMI ID in your AWS region.

#### Step 2: Initialize Terraform

```bash
terraform init
```

#### Step 3: Create Dev workspace

```bash
terraform workspace new dev
```

#### Step 4: Create QA workspace

```bash
terraform workspace new qa
```

#### Step 5: Create Production workspace

```bash
terraform workspace new prod
```

#### Step 6: List workspaces

```bash
terraform workspace list
```

Example output:

```text
default
dev
qa
* prod
```

The `*` indicates the currently selected workspace.

#### Step 7: Select Dev workspace

```bash
terraform workspace select dev
```

#### Step 8: Apply infrastructure

```bash
terraform plan -var="instance_type=t3.micro"

terraform apply -var="instance_type=t3.micro"
```

Repeat with the QA and Production workspaces, using the appropriate instance types and configuration values.

**Important:** Each workspace has a separate state, but the configuration and variable declarations are shared. You must explicitly supply environment-specific values.

### 2.6 What is terraform.workspace?

Terraform provides a built-in expression:

```hcl
terraform.workspace
```

It returns the name of the currently selected workspace.

Example:

```hcl
resource "aws_instance" "web" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = "${terraform.workspace}-ec2"
  }
}
```

If the selected workspace is `dev`, the EC2 Name tag becomes:

```text
dev-ec2
```

If the selected workspace is `prod`, the Name tag becomes:

```text
prod-ec2
```

### 2.7 Workspace State Storage

Terraform stores separate state for each workspace.

For the local backend, the state structure is generally:

```text
terraform-project/
│
├── main.tf
├── variables.tf
├── terraform.tfvars
│
└── terraform.tfstate.d/
    │
    ├── dev/
    │   └── terraform.tfstate
    │
    ├── qa/
    │   └── terraform.tfstate
    │
    └── prod/
        └── terraform.tfstate
```

The `default` workspace uses the root `terraform.tfstate` file.

For remote backends, workspace states are stored using backend-specific state paths or keys.

### 2.8 Difference Between Terraform Modules and Workspaces

| Terraform Modules | Terraform Workspaces |
|---|---|
| Used for code reusability | Used for separate state instances |
| Organize infrastructure into components | Separate state for the same configuration |
| Can create VPC, EC2, S3 modules | Can maintain dev, QA and prod state |
| Use `module` blocks | Use `terraform workspace` commands |
| Accept input variables | Can use the current workspace name |
| Can be local or remote | Workspaces are associated with a Terraform working directory and backend |

**Remember:**

Modules = Reusable infrastructure code.

Workspaces = Multiple separate state instances for the same configuration.

---

# 3. Terraform Workspaces vs Separate Environment Folders

There are two common ways to manage environments.

### Approach 1: Terraform Workspaces

```text
terraform-project/
│
├── main.tf
├── variables.tf
├── outputs.tf
└── terraform.tfvars
```

Use separate workspaces:

- dev
- qa
- prod

### Approach 2: Separate Environment Directories

```text
terraform-project/
│
├── modules/
│   ├── vpc/
│   └── ec2/
│
└── environments/
    ├── dev/
    │   ├── main.tf
    │   └── terraform.tfvars
    │
    ├── qa/
    │   ├── main.tf
    │   └── terraform.tfvars
    │
    └── prod/
        ├── main.tf
        └── terraform.tfvars
```

Each environment can call the same reusable modules but maintain its own root configuration and state.

### 3.1 Which Approach Is Used in Real-Time Projects?

| Scenario | Recommended approach |
|---|---|
| Learning and practicing Terraform | Workspaces are useful |
| Small environments with nearly identical infrastructure | Workspaces can be suitable |
| Different environments with similar infrastructure | Shared modules with separate root configurations |
| Production environments needing strict isolation | Separate configurations and independently managed remote state |
| Environments with different permissions or deployment lifecycles | Separate configurations and state boundaries |

**Production caution:**

Terraform workspaces are not a strong security boundary. They share the same configuration, backend configuration, and often the same credentials and access model.

For important production environments, separate root configurations and remote state with appropriate access controls are often safer.

---

# 4. Common Terraform Commands – Quick Reference

## Module-related commands

```bash
terraform init
terraform get
terraform validate
terraform plan
terraform apply
terraform output
terraform destroy
```

`terraform get` downloads and updates child modules. `terraform init` also initializes modules and is normally the command you use first.

## Workspace-related commands

```bash
terraform workspace list

terraform workspace show

terraform workspace new dev

terraform workspace new qa

terraform workspace new prod

terraform workspace select dev

terraform workspace select prod

terraform workspace delete qa
```

**Warning:** Before deleting a workspace, check its state and resources. A workspace with managed resources cannot simply be deleted without first managing those resources appropriately.

---

# 5. Important Interview Questions and Answers

### Q1. What is a Terraform module?

A Terraform module is a collection of Terraform configuration files that can be reused to provision infrastructure.

### Q2. Why do we use Terraform modules?

To improve code reusability, avoid duplication, standardize infrastructure, and make maintenance easier.

### Q3. What is a root module?

The root module is the main working directory where Terraform commands are executed.

### Q4. What is a child module?

A child module is a module called from another module using a `module` block.

### Q5. How do you pass values to a module?

Using input variables.

### Q6. How do you retrieve values from a child module?

Using outputs, such as:

```hcl
module.dev_vpc.vpc_id
```

### Q7. What is a Terraform workspace?

A workspace is a separate state instance for the same Terraform configuration.

### Q8. What is the default workspace?

`default` is the workspace Terraform creates automatically when a working directory is initialized.

### Q9. How do you create a workspace?

```bash
terraform workspace new dev
```

### Q10. How do you switch workspaces?

```bash
terraform workspace select dev
```

### Q11. What is terraform.workspace?

It is a built-in Terraform expression that returns the name of the currently selected workspace.

### Q12. What is the difference between modules and workspaces?

Modules provide reusable infrastructure code. Workspaces maintain multiple separate state instances for the same configuration.

### Q13. Can multiple environments use the same module?

Yes. We can call the same module multiple times and pass different input variables.

### Q14. Do workspaces create separate AWS accounts?

No. Workspaces do not create AWS accounts. They only separate Terraform state. AWS account selection is controlled by provider configuration and credentials.

### Q15. Are Terraform workspaces suitable for production isolation?

Not necessarily. Workspaces do not provide strong security isolation. Separate configurations, remote state and access controls may be more appropriate for production.

---

# 6. Practical Learning Checklist

## Modules

- [ ] Create a local VPC module.
- [ ] Create module input variables.
- [ ] Create module outputs.
- [ ] Call the same module twice.
- [ ] Create reusable EC2 module.
- [ ] Create reusable security group module.
- [ ] Understand local and remote modules.
- [ ] Explore Terraform Registry modules.

## Workspaces

- [ ] Check the default workspace.
- [ ] Create dev workspace.
- [ ] Create QA workspace.
- [ ] Create production workspace.
- [ ] Switch between workspaces.
- [ ] Deploy EC2 in separate workspaces.
- [ ] Verify workspace-specific state.
- [ ] Understand workspace deletion and state management.

---

# 7. Final Revision

| Concept | Remember |
|---|---|
| Terraform module | Reusable collection of Terraform code |
| Root module | Main Terraform working directory |
| Child module | Module called by another module |
| Input variable | Passes values into a module |
| Output | Exposes values from a module |
| Local module | Module stored locally |
| Remote module | Module fetched from an external source |
| Terraform workspace | Separate state instance |
| Default workspace | Automatically created workspace |
| `terraform.workspace` | Returns selected workspace name |

**Interview one-line answer:**

Terraform modules help us reuse and organize infrastructure code, while Terraform workspaces allow us to manage multiple independent state instances using the same Terraform configuration.