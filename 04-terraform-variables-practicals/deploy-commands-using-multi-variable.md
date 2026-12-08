## Deploy Dev

terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"

## Deploy QA

terraform plan -var-file="qa.tfvars"
terraform apply -var-file="qa.tfvars"

## Deploy Production

terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"

## Production note: These commands use the same Terraform state by default. For real separate environments, use separate state files or separate root directories with independent backends/workspaces as appropriate. Never accidentally apply a QA or production configuration to the wrong state.