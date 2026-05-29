# daash-dataplatform-infra


## Prerequisites
Before using these Terraform configurations, ensure you have the following:

- Terraform: Version 1.5 or higher.
- AWS CLI: Installed and configured with appropriate credentials.
- State Storage: An S3 bucket or similar for Terraform state management.

## How Terraform Works?
Terraform works with different providers (AWS, Google CLoud, Azure, Docker, K8s, etc.)

After creating Terraform Files (tf), terraform commands:

- **init/** → downloads the required executable apps dependent on providers.
- **validate/** → confirms the tf files.
- **plan/** → dry-run for the infrastructure, not actually running/provisioning the infrastructure
- **apply/** → runs/provisions the infrastructure
- **destroy/** → deletes the infrastructure

-  Main Commands:
```
terraform init
terraform validate
terraform plan            # ask for confirmation (yes/no), after running command
terraform apply           # ask for confirmation (yes/no), after running command
terraform destroy         # ask for confirmation (yes/no), after running command
```
- Command Variants:
```
terraform plan --var-file="terraform-dev.tfvars"            # specific variable files
terraform apply -auto-approve                               # no ask for confirmation
terraform apply --var-file="terraform-prod.tfvars"          # specific variable files
terraform destroy --var-file="terraform-prod.tfvars"        # specific variable files
```

## Terraform Workflow:

- TF state file stores the latest status of the infrastructure after running "apply" command.

- TF state file deletes the status of the infrastructure after running "destroy" command.

- TF state files are stored:

- on local PC
- on remote cloud (AWS S3, Terraform Cloud)

## Terraform File Components

- Terraform file has different components to define infrastructure for different purposes.
    - Providers,
    - Resources,
    - Variables,
    - Modules,

## Providers
- Terraform supports for different providers (AWS).

- Terraform downloads required executable files from own cloud to run IaC (code) for the corresponding providers.

## Resources
- Resources are used to define for different cloud components and objects (e.g. EC2 instances, VPC, VPC Compoenents: Router Tables, Subnets, IGW, .., Lambda, RDS, S3 Buckets, etc.).

- To learn the details, features of the cloud components, you should know how the cloud works, which components cloud have, how to configure the cloud components.

- **Syntax**:

    - resource <AWS_Object> <User_Defined_Variable_Name_With_Underscore> {}

        - e.g. resource "aws_instance" "instance" {}
        - e.g. resource "aws_vpc" "my_vpc" {}
        - e.g. resource "aws_subnet" "public" {}
        - e.g. resource "aws_security_group" "allow_ssh" {}

## Variables (tfvar)

- Variables help to avoid hard coding on the infrastructure code.
- The Terraform language uses the following types for its values:
    - string: a sequence of Unicode characters representing some text, like "hello".
    - number: a numeric value. The number type can represent both whole numbers like 15 and fractional values like 6.283185.
    - bool: a boolean value, either true or false. bool values can be used in conditional logic.
    - list (or tuple): a sequence of values, like ["one", "two"]. Elements in a list or tuple are identified by consecutive whole numbers, starting with zero.
    - map (or object): a group of values identified by named labels, like {name = "Mabel", age = 52}.
    - Strings, numbers, and bools are sometimes called primitive types. Lists/tuples and maps/objects are sometimes called complex types, structural types, or collection types.
- Normally, if you define variables, after running "terraform apply" command, on the terminal, stdout requests from the user to enter variables.

- But, if the "tfvar" file is defined, variables in the "tfvar" file are entered automatically in the corresponding variable fields.


## Modules

- "Modules" helps organize configuration, encapsulation, re-usability and consistency.

- "Modules" is the structure/container for multiple resources that are used together.

- Each modules usually have variables.tf that is configured from the parent tf file.

- AWS modules for different components (VPC, IAM, SG, S3, Lambda, RDS, etc.)