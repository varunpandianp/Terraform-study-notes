# Terraform Hands-on Practical – AWS EC2, EBS & Terraform Lifecycle

## 1. Practical Objective

In this practical, we will use Terraform to provision AWS infrastructure.

### Tasks

1. Configure the AWS provider.
2. Define Terraform input variables.
3. Create an EC2 instance.
4. Create an EBS volume.
5. Attach the EBS volume to the EC2 instance.
6. Configure Terraform outputs.
7. Execute Terraform lifecycle commands.
8. Verify infrastructure in AWS.
9. Destroy infrastructure using Terraform.

### Architecture

```text
                 Terraform
                     |
             AWS Provider
                     |
              AWS Infrastructure
                     |
              EC2 Instance
                     |
              EBS Attachment
                     |
                EBS Volume
```

---

## 2. Prerequisites

Before starting this practical:

- AWS account.
- Terraform installed.
- AWS CLI installed.
- AWS credentials configured.
- Git installed.
- IntelliJ or VS Code.
- Basic knowledge of EC2 and EBS.

### Verify Terraform

```bash
terraform version
```

### Verify AWS CLI

```bash
aws --version
```

### Verify AWS credentials

```bash
aws sts get-caller-identity
```

This command verifies the AWS identity currently being used.

---

## 3. Create Project Directory

Create a new Terraform project:

```bash
mkdir terraform-ec2-ebs-practical
cd terraform-ec2-ebs-practical
```

### Project Structure

```text
terraform-ec2-ebs-practical/
│
├── provider.tf
├── variables.tf
├── terraform.tfvars
├── instance.tf
├── ebs.tf
├── attach.tf
├── outputs.tf
└── .gitignore
```

### File responsibilities

| File | Responsibility |
|---|---|
| provider.tf | AWS provider configuration |
| variables.tf | Variable declarations |
| terraform.tfvars | Variable values |
| instance.tf | EC2 creation |
| ebs.tf | EBS volume creation |
| attach.tf | Attach EBS to EC2 |
| outputs.tf | Display resource information |
| .gitignore | Ignore sensitive and generated files |

---

## 4. Configure AWS Provider – provider.tf

The AWS provider allows Terraform to communicate with AWS APIs.

Create `provider.tf`:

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

### Explanation

- `terraform`: Defines Terraform requirements.
- `required_providers`: Specifies the required provider.
- `source`: Identifies the AWS provider.
- `version`: Defines the acceptable provider version range.
- `provider "aws"`: Configures the AWS provider.
- `region`: Defines the AWS region where resources will be created.

The provider version above is an example. Terraform will resolve a compatible version during initialization.

---

## 5. Declare Variables – variables.tf

Variables help us avoid hardcoding values in resource configurations.

Create `variables.tf`:

```hcl
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "ami_id" {
  description = "Amazon Linux AMI ID"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "instance_name" {
  description = "EC2 instance name"
  type        = string
  default     = "terraform-ec2"
}

variable "availability_zone" {
  description = "Availability zone for EC2 and EBS"
  type        = string
  default     = "us-west-2a"
}

variable "ebs_size" {
  description = "EBS volume size in GB"
  type        = number
  default     = 5
}

variable "ebs_name" {
  description = "EBS volume name"
  type        = string
  default     = "terraform-ebs"
}
```

### Why do we need variables?

Suppose we want to change the EC2 instance type.

Without variables, we need to edit the resource configuration.

With variables, we can change the value in `terraform.tfvars` without modifying the resource definition.

---

## 6. Assign Variable Values – terraform.tfvars

Create `terraform.tfvars`:

```hcl
aws_region        = "us-west-2"
ami_id            = "ami-xxxxxxxx"
instance_type     = "t3.micro"
instance_name     = "terraform-ec2"
availability_zone = "us-west-2a"
ebs_size          = 5
ebs_name          = "terraform-ebs"
```

**Important:**

Replace `ami-xxxxxxxx` with a valid Amazon Linux AMI ID available in your selected AWS region.

You can find an AMI in the EC2 console or retrieve one through AWS CLI.

Example AWS CLI query:

```bash
aws ec2 describe-images \
  --owners amazon \
  --filters "Name=name,Values=al2023-ami-*-x86_64" \
  --query 'Images[*].[ImageId,Name]' \
  --output table \
  --region us-west-2
```

Choose an appropriate current AMI ID.

The selected AMI must be compatible with the instance architecture.

---

## 7. Create EC2 Instance – instance.tf

Create `instance.tf`:

```hcl
resource "aws_instance" "example_instance" {
  ami               = var.ami_id
  instance_type     = var.instance_type
  availability_zone = var.availability_zone

  tags = {
    Name = var.instance_name
  }
}
```

### Explanation

| Argument | Purpose |
|---|---|
| `resource` | Declares an AWS resource |
| `aws_instance` | AWS EC2 resource type |
| `example_instance` | Terraform resource label |
| `ami` | AMI ID |
| `instance_type` | EC2 instance type |
| `availability_zone` | EC2 Availability Zone |
| `tags` | Resource identification |

Terraform creates the EC2 instance through the AWS provider.

Note: This example uses the default VPC and default networking behavior. If you use a custom VPC, you will need to configure the subnet and security group.

---

## 8. Create EBS Volume – ebs.tf

Create `ebs.tf`:

```hcl
resource "aws_ebs_volume" "example_ebs" {
  availability_zone = var.availability_zone
  size              = var.ebs_size
  type              = "gp3"

  tags = {
    Name = var.ebs_name
  }
}
```

### Explanation

| Argument | Purpose |
|---|---|
| `aws_ebs_volume` | AWS EBS resource type |
| `availability_zone` | EBS volume Availability Zone |
| `size` | Volume capacity in GB |
| `type` | EBS volume type |
| `tags` | Volume identification |

### Why do we specify Availability Zone?

An EBS volume must be attached to an EC2 instance in the same Availability Zone.

Example:

```text
EC2 Instance: us-west-2a
EBS Volume:   us-west-2a

Attachment:  Successful
```

If the EC2 instance and EBS volume are in different Availability Zones, attachment fails.

---

## 9. Attach EBS Volume – attach.tf

Create `attach.tf`:

```hcl
resource "aws_volume_attachment" "ebs_attachment" {
  device_name = "/dev/sdh"

  volume_id = aws_ebs_volume.example_ebs.id

  instance_id = aws_instance.example_instance.id
}
```

### Explanation

**device_name**

The requested device name for the attachment.

**volume_id**

```hcl
aws_ebs_volume.example_ebs.id
```

References the EBS volume created in `ebs.tf`.

**instance_id**

```hcl
aws_instance.example_instance.id
```

References the EC2 instance created in `instance.tf`.

### Important Terraform concept: Resource references

Terraform automatically understands the dependencies.

```text
EC2 Instance ---------\
                       \
                        EBS Attachment
                       /
EBS Volume -----------/
```

Terraform knows that the EC2 instance and EBS volume must exist before it can attach the volume.

**Important:** `/dev/sdh` is the requested attachment device name. On Nitro-based instances, Linux commonly exposes EBS volumes as NVMe devices such as `/dev/nvme1n1`. Identify the actual disk using `lsblk`.

---

## 10. Configure Outputs – outputs.tf

Outputs display useful information after Terraform creates resources.

Create `outputs.tf`:

```hcl
output "ec2_instance_id" {
  description = "Created EC2 instance ID"
  value       = aws_instance.example_instance.id
}

output "ec2_public_ip" {
  description = "EC2 public IP address, if assigned"
  value       = aws_instance.example_instance.public_ip
}

output "ebs_volume_id" {
  description = "Created EBS volume ID"
  value       = aws_ebs_volume.example_ebs.id
}

output "ec2_availability_zone" {
  description = "EC2 Availability Zone"
  value       = aws_instance.example_instance.availability_zone
}
```

To display the outputs:

```bash
terraform output
```

---

## 11. Configure .gitignore

Create `.gitignore`:

```gitignore
terraform/.terraform/

*.tfstate
*.tfstate.*

*.tfplan

terraform.tfvars

crash.log
```

### Why do we need .gitignore?

We should avoid committing:

- Terraform state files.
- AWS credentials.
- Sensitive variable values.
- Local Terraform working directory.
- Saved plans that may contain sensitive information.

Commit `.terraform.lock.hcl` to Git so the project retains its selected provider versions and checksums.

If you use a non-sensitive example variable file, you can commit `terraform.tfvars.example` instead of your actual `terraform.tfvars`.

---

# 12. Terraform Lifecycle Practical

Now we will execute the Terraform commands one by one.

## Step 1: terraform init

```bash
terraform init
```

Purpose:

- Initialize the working directory.
- Download AWS provider plugin.
- Install required modules.
- Create `.terraform` directory.
- Create or update `.terraform.lock.hcl`.

Expected result:

```text
Terraform has been successfully initialized!
```

## Step 2: terraform fmt

```bash
terraform fmt
```

Purpose:

Formats Terraform files into a standard readable structure.

To format files in subdirectories:

```bash
terraform fmt -recursive
```

To check formatting without changing files:

```bash
terraform fmt -check
```

## Step 3: terraform validate

```bash
terraform validate
```

Purpose:

Checks Terraform configuration syntax and internal consistency.

Expected result:

```text
Success! The configuration is valid.
```

## Step 4: terraform plan

```bash
terraform plan
```

Purpose:

Previews the infrastructure changes Terraform intends to make.

You should see proposed creation of:

- One EC2 instance.
- One EBS volume.
- One EBS attachment.

Save the execution plan:

```bash
terraform plan -out=tfplan
```

## Step 5: terraform apply

```bash
terraform apply
```

Review the plan and type:

```text
yes
```

Alternatively, apply a previously saved plan:

```bash
terraform apply tfplan
```

Terraform now provisions the EC2 instance, EBS volume and attachment.

## Step 6: Verify outputs

```bash
terraform output
```

Display resource details:

```bash
terraform show
```

List resources in state:

```bash
terraform state list
```

Expected resource addresses:

```text
aws_instance.example_instance
aws_ebs_volume.example_ebs
aws_volume_attachment.ebs_attachment
```

## Step 7: Verify in AWS Console

Open AWS Console.

Check:

**EC2 → Instances**

Confirm your EC2 instance is created.

**EC2 → Elastic Block Store → Volumes**

Confirm your EBS volume is created and attached.

Check the Availability Zone of both resources.

---

# 13. Configure the Attached EBS Volume Inside Linux

Terraform has created and attached the volume.

However, the volume is not automatically formatted or mounted by this configuration.

We need to prepare the filesystem inside the EC2 operating system.

### Step 1: Connect to EC2

Connect using SSH or AWS Systems Manager Session Manager.

### Step 2: Identify the attached volume

```bash
lsblk
```

Example:

```text
NAME          SIZE TYPE MOUNTPOINTS
nvme0n1        8G disk
├─nvme0n1p1    8G part /
nvme1n1        5G disk
```

Here, `/dev/nvme1n1` is an illustrative additional disk. Confirm the actual device before continuing.

### Step 3: Create filesystem

Only if the new disk is blank and contains no data:

```bash
sudo mkfs -t ext4 /dev/nvme1n1
```

This creates an ext4 filesystem.

**Warning:** Formatting a disk can destroy existing data.

### Step 4: Create mount directory

```bash
sudo mkdir -p /data
```

### Step 5: Mount EBS volume

```bash
sudo mount /dev/nvme1n1 /data
```

### Step 6: Verify mount

```bash
df -h
```

### Step 7: Make mount persistent

Find the volume UUID:

```bash
sudo blkid /dev/nvme1n1
```

Add its UUID to `/etc/fstab`:

```text
UUID=<your-volume-uuid> /data ext4 defaults,nofail 0 2
```

Test:

```bash
sudo mount -a
```

Now the mount is configured to persist after reboot.

**Important:** Terraform attachment and Linux filesystem/mount configuration are separate operations. You can automate the Linux steps later using EC2 user data, cloud-init or Ansible.

---

# 14. Terraform Destroy Practical

After completing the practical, clean up your AWS resources.

Run:

```bash
terraform destroy
```

Terraform displays the proposed destruction.

Type:

```text
yes
```

Terraform destroys the resources it manages.

### Verify cleanup

```bash
terraform state list
```

After successful destruction, the resources should no longer appear in the state.

Check AWS Console:

- EC2 instance terminated.
- EBS attachment removed.
- EBS volume deleted, if Terraform manages it and it is not retained.

**Warning:** Destroying an EBS volume permanently deletes its data unless you have a backup or snapshot.

---

# 15. Troubleshooting

## Issue 1: Invalid AMI ID

Error:

```text
InvalidAMIID.NotFound
```

Reason:

- AMI does not exist in the selected region.
- Incorrect AMI ID.
- AMI is not available to your account.

Solution:

Find an AMI in the same region and update `terraform.tfvars`.

## Issue 2: EBS Availability Zone mismatch

Error:

```text
InvalidVolume.ZoneMismatch
```

Reason:

EC2 and EBS are in different Availability Zones.

Solution:

Make sure both resources use the same Availability Zone.

## Issue 3: AWS credentials not found

Error:

```text
No valid credential sources found
```

Solution:

```bash
aws configure list
aws sts get-caller-identity
```

If using a named profile:

```bash
export AWS_PROFILE=dev
```

Then retry:

```bash
terraform plan
```

## Issue 4: Terraform command not found

Check:

```bash
terraform version
```

If not found, verify that the Terraform installation directory is configured in PATH.

## Issue 5: EBS volume not visible inside Linux

Check:

```bash
lsblk
```

Also verify the attachment status in the AWS EC2 console.

---

# 16. Practical Interview Questions

**Q1. How do you create an EC2 instance using Terraform?**

Declare an `aws_instance` resource, configure the AMI and instance type, then run `terraform init`, `terraform plan` and `terraform apply`.

**Q2. How do you create an EBS volume?**

Use the `aws_ebs_volume` resource and specify the Availability Zone, size and volume type.

**Q3. How do you attach an EBS volume to EC2?**

Use the `aws_volume_attachment` resource with the EBS volume ID and EC2 instance ID.

**Q4. Why must EC2 and EBS be in the same Availability Zone?**

An EBS volume is an Availability Zone-scoped resource and can only be attached to an instance in the same Availability Zone.

**Q5. Does Terraform automatically format and mount EBS?**

Not with the `aws_ebs_volume` and `aws_volume_attachment` resources alone. Filesystem creation and mounting are operating-system configuration tasks.

**Q6. Why do we use variables.tf?**

To declare reusable input variables and avoid hardcoding configuration values.

**Q7. Why do we use outputs.tf?**

To expose useful information such as EC2 IDs, public IPs and EBS volume IDs after provisioning.

**Q8. How does Terraform know which resource to create first?**

Terraform builds a dependency graph using resource references and explicit dependencies.

**Q9. What is the purpose of terraform plan?**

It previews proposed infrastructure changes before execution.

**Q10. What happens when we run terraform destroy?**

Terraform destroys the resources it manages in the current configuration and state, subject to lifecycle settings and dependencies.

---

# 17. Practical Completion Checklist

- [ ] Create Terraform project directory.
- [ ] Create `provider.tf`.
- [ ] Configure AWS provider.
- [ ] Create `variables.tf`.
- [ ] Create `terraform.tfvars`.
- [ ] Create `instance.tf`.
- [ ] Create `ebs.tf`.
- [ ] Create `attach.tf`.
- [ ] Create `outputs.tf`.
- [ ] Configure `.gitignore`.
- [ ] Run `terraform init`.
- [ ] Run `terraform fmt`.
- [ ] Run `terraform validate`.
- [ ] Run `terraform plan`.
- [ ] Run `terraform apply`.
- [ ] Verify EC2 instance.
- [ ] Verify EBS volume.
- [ ] Verify EBS attachment.
- [ ] Connect to EC2.
- [ ] Identify attached disk using `lsblk`.
- [ ] Create filesystem.
- [ ] Mount EBS volume.
- [ ] Configure persistent mount.
- [ ] Run `terraform destroy`.
- [ ] Verify AWS resource cleanup.

---

# 18. Key Learning Outcomes

After completing this practical, you should understand:

1. How Terraform connects to AWS through a provider.
2. How to use separate `.tf` files in one root module.
3. How to declare and assign input variables.
4. How to create EC2 instances using Terraform.
5. How to create EBS volumes.
6. How to attach EBS volumes to EC2.
7. How resource references establish dependencies.
8. How Terraform lifecycle commands work.
9. How to format and mount an attached EBS volume in Linux.
10. How to clean up Terraform-managed infrastructure.

**Practical name:** AWS EC2 and EBS Provisioning Using Terraform with Complete Lifecycle Management.