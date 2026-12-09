10. Interview Questions

Q1. What is the difference between input variables and local values?

Input variables receive values from outside the configuration. Local values define reusable expressions inside the configuration.

Q2. What is the purpose of output values?

Outputs expose useful information from Terraform-managed resources.

Q3. What is TF_VAR?

It is an environment variable prefix used to provide values for Terraform input variables.

Example:

export TF_VAR_instance_type="t3.micro"

Q4. What is Terraform variable precedence?

It defines which assigned value Terraform uses when the same input variable is supplied through multiple sources.

Q5. What is a VPC?

A VPC is a logically isolated virtual network in AWS.

Q6. What is a subnet?

A subnet is a smaller IP address range inside a VPC.

Q7. What is an Internet Gateway?

An Internet Gateway allows eligible VPC resources to communicate with the internet when routing and addressing are correctly configured.

Q8. What is a route table?

A route table contains rules that determine where network traffic from a subnet is directed.

Q9. What is a route table association?

It associates a subnet with a route table.

Q10. What makes a subnet public?

A route to an Internet Gateway in its associated route table, together with the required addressing and security configuration, makes internet connectivity possible.

Q11. Can a private subnet access the internet?

Not directly through an Internet Gateway. It can have outbound internet access through a NAT Gateway or another suitable network path.