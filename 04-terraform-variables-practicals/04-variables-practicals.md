# Terraform – Session 2: Variables, Precedence & AWS VPC

## 1. What are Terraform Variables?

Terraform variables allow us to pass dynamic values into Terraform configurations instead of hardcoding values inside resource blocks.

Variables make Terraform configurations:

- Reusable
- Flexible
- Easy to maintain
- Environment-independent
- Easier to manage across Dev, QA and Production

### Without variables

```hcl
resource "aws_instance" "example" {
  ami           = "ami-123456"
  instance_type = "t3.micro"
}
```

If we want to change the instance type, we need to modify the resource configuration.

### With variables

```hcl
resource "aws_instance" "example" {
  ami           = var.ami_id
  instance_type = var.instance_type
}
```

Now we can change the values without modifying the resource block.

---

## 2. Four Commonly Used Terraform Variable Categories

In Terraform, people commonly discuss four categories of values:

1. Input variables
2. Local values
3. Output values
4. Environment variables

**Important:** These are not four official types of Terraform input variables. Input, local and output values are Terraform language constructs; environment variables are supplied through the execution environment.

### 2.1 Input Variables

Input variables allow users to pass values into a Terraform configuration.

They are declared using the `variable` block.

Example – `variables.tf`:

```hcl
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "EC2 AMI ID"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}
```

Using variables inside resources:

```hcl
resource "aws_instance" "example" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Environment = var.environment
  }
}
```

Here, `var.instance_type` accesses the input variable.

**Real-time use cases:**

- Passing different EC2 instance types.
- Passing VPC CIDR blocks.
- Passing subnet CIDR blocks.
- Passing AWS region.
- Passing environment names.
- Passing database configurations.

### 2.2 Local Values

Local values allow us to define reusable expressions or calculated values inside Terraform.

They are declared using the `locals` block.

Example:

```hcl
locals {
  project_name = "payment-app"

  common_tags = {
    Project     = local.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
```

Use local values in a resource:

```hcl
resource "aws_instance" "example" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = local.common_tags
}
```

Access local values using:

```hcl
local.project_name
```

**Real-time use cases:**

- Common resource tags.
- Resource naming conventions.
- Calculating subnet CIDRs.
- Reusing configuration expressions.
- Standardizing naming across environments.

### 2.3 Output Values

Output values expose useful information from Terraform after resources are created.

They are declared using the `output` block.

Example – `outputs.tf`:

```hcl
output "instance_id" {
  description = "Created EC2 instance ID"
  value       = aws_instance.example.id
}

output "public_ip" {
  description = "EC2 public IP"
  value       = aws_instance.example.public_ip
}
```

Run:

```bash
terraform output
```

Example output:

```text
instance_id = "i-0123456789abcdef0"
public_ip   = "54.x.x.x"
```

**Real-time use cases:**

- Displaying EC2 instance IDs.
- Displaying public IP addresses.
- Displaying VPC IDs.
- Sharing subnet IDs with another configuration.
- Exposing load balancer DNS names.

### 2.4 Environment Variables

Environment variables are values supplied through the operating system or shell.

Terraform recognizes environment variables prefixed with `TF_VAR_` as input variable values.

Example:

```bash
export TF_VAR_instance_type="t3.small"
```

For Windows PowerShell:

```powershell
$env:TF_VAR_instance_type = "t3.small"
```

If `instance_type` is declared in `variables.tf`, Terraform can automatically use this value.

Example:

```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
```

The environment variable overrides the default.

**Real-time use cases:**

- CI/CD pipelines.
- GitHub Actions.
- Jenkins pipelines.
- Supplying environment-specific configuration.
- Passing sensitive values without writing them directly into `.tf` files.

Note: Environment variables are not automatically secure. Protect CI/CD logs, runner environments and secret values.

---

## 3. Terraform Variable Types

Input variables also support different data types.

| Type | Description | Example |
|---|---|---|
| string | Text value | `"t3.micro"` |
| number | Numeric value | `10` |
| bool | True or false | `true` |
| list | Ordered collection | `["a", "b"]` |
| set | Unique collection | `toset(["a", "b"])` |
| map | Key-value collection | `{dev = "t3.micro"}` |
| object | Structured attributes | `{name = "app", size = 10}` |
| tuple | Ordered values with defined element types | `["app", 10]` |

Example:

```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "volume_size" {
  type    = number
  default = 10
}

variable "enable_monitoring" {
  type    = bool
  default = true
}

variable "availability_zones" {
  type    = list(string)
  default = ["us-west-2a", "us-west-2b"]
}

variable "instance_tags" {
  type = map(string)

  default = {
    Environment = "dev"
    Project     = "demo"
  }
}
```

---

## 4. Terraform Variable Precedence

Terraform supports multiple ways of assigning input variable values.

When the same variable is assigned from multiple sources, Terraform follows a precedence order.

### Variable precedence – lowest to highest

| Priority | Source | Example |
|---|---|---|
| 1 | Variable default | `default = "t3.micro"` |
| 2 | `terraform.tfvars` | `instance_type = "t3.small"` |
| 3 | `*.auto.tfvars` files | `dev.auto.tfvars` |
| 4 | `-var` and `-var-file` CLI arguments | `-var="instance_type=t3.large"` |
| 5 | Environment variables | `TF_VAR_instance_type` |

**Important:** If multiple `-var` or `-var-file` arguments are supplied, later assignments take precedence over earlier assignments. Environment variables have lower precedence than variable definition files and CLI assignments.

### Example

`variables.tf`:

```hcl
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
```

`terraform.tfvars`:

```hcl
instance_type = "t3.small"
```

`dev.auto.tfvars`:

```hcl
instance_type = "t3.medium"
```

Environment variable:

```bash
export TF_VAR_instance_type="t3.large"
```

Run:

```bash
terraform plan
```

The value will be:

```text
t3.medium
```

Why?

Because auto-loaded variable files have higher precedence than the default and environment variable.

Now run:

```bash
terraform plan -var="instance_type=t3.xlarge"
```

The final value will be:

```text
t3.xlarge
```

Because the CLI `-var` argument has higher precedence.

### Important CLI example

```bash
terraform plan \
  -var-file="dev.tfvars" \
  -var="instance_type=t3.large"
```

The explicit `-var` value takes precedence over the value from `dev.tfvars`.

---

## 5. Real-Time DevOps Example – Dev, QA and Production

Suppose a company has three environments.

| Environment | EC2 Instance Type | Environment |
|---|---|---|
| Dev | t3.micro | dev |
| QA | t3.small | qa |
| Production | t3.medium | prod |

Instead of writing three separate EC2 configurations, we can reuse one Terraform configuration.

### Project structure

```text
terraform-environments/
│
├── provider.tf
├── variables.tf
├── main.tf
├── dev.tfvars
├── qa.tfvars
└── prod.tfvars
```

`variables.tf`:

```hcl
variable "instance_type" {
  type = string
}

variable "environment" {
  type = string
}
```

`main.tf`:

```hcl
resource "aws_instance" "app" {
  ami           = "ami-xxxxxxxx"
  instance_type = var.instance_type

  tags = {
    Name        = "application"
    Environment = var.environment
  }
}
```

`dev.tfvars`:

```hcl
instance_type = "t3.micro"
environment   = "dev"
```

`qa.tfvars`:

```hcl
instance_type = "t3.small"
environment   = "qa"
```

`prod.tfvars`:

```hcl
instance_type = "t3.medium"
environment   = "prod"
```

### Deploy Dev

```bash
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

### Deploy QA

```bash
terraform plan -var-file="qa.tfvars"
terraform apply -var-file="qa.tfvars"
```

### Deploy Production

```bash
terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"
```

**Production note:** These commands use the same Terraform state by default. For real separate environments, use separate state files or separate root directories with independent backends/workspaces as appropriate. Never accidentally apply a QA or production configuration to the wrong state.

---


