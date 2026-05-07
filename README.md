# Terraform: Basic Usage Sequence & Architecture

## Terraform Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                   Terraform Workflow                         │
└─────────────────────────────────────────────────────────────┘

┌──────────────┐      ┌──────────────┐      ┌──────────────┐
│   Write      │      │    Plan      │      │    Apply     │
│ Configuration│─────→│ Changes      │─────→│ Infrastructure
│  (.tf files) │      │              │      │              │
└──────────────┘      └──────────────┘      └──────────────┘
       │                      │                      │
       │                      │                      │
       ▼                      ▼                      ▼
    terraform          terraform              terraform
     validate            plan                  apply
```

## Core Components

### 1. **Terraform State File** (`terraform.tfstate`)
- Tracks infrastructure resources
- Maps resource IDs to Terraform resource names
- Maintains resource metadata
- **Important**: Keep secure and back up regularly

### 2. **Provider Plugins**
- Bridge between Terraform and cloud providers (AWS, Azure, GCP, etc.)
- Downloaded and cached in `.terraform/plugins/`
- Manage API interactions

### 3. **Configuration Files** (`.tf`)
- Describe desired infrastructure state
- Written in HCL (HashiCorp Configuration Language)
- Can be organized across multiple files

---

## Basic Usage Sequence

### Step 1: Initialize Working Directory
```bash
terraform init
```
**What it does:**
- Creates `.terraform/` directory
- Downloads provider plugins
- Initializes backend configuration
- Prepares environment for other commands

**Output:**
- `.terraform.lock.hcl` (locks provider versions)
- Downloaded provider plugins

---

### Step 2: Format & Validate Configuration
```bash
terraform fmt
terraform validate
```

**terraform fmt** - Auto-format code
- Fixes indentation
- Standardizes syntax

**terraform validate** - Check syntax
- Catches configuration errors
- Validates HCL syntax
- **Does NOT** require cloud credentials

---

### Step 3: Plan Changes
```bash
terraform plan
```
**What it does:**
- Queries current infrastructure state
- Compares with desired configuration
- Outputs execution plan (what will be created/modified/destroyed)
- No changes are applied

**Output shows:**
- `+` = Resources to create
- `-` = Resources to destroy
- `~` = Resources to modify
- `±` = Attribute changes

---

### Step 4: Apply Changes
```bash
terraform apply
```
**What it does:**
- Executes the plan
- Makes actual changes to cloud infrastructure
- Updates `.tfstate` file
- Creates `.tfstate.backup`

**Typical flow:**
1. Shows plan again
2. Prompts: "Do you want to perform these actions?"
3. Type `yes` to confirm
4. Creates/modifies/destroys resources
5. Updates state file

---

### Step 5: Inspect Resources
```bash
terraform show              # Display current state
terraform state list        # List all resources
terraform state show <resource>  # Details of specific resource
```

---

### Step 6: Destroy Infrastructure
```bash
terraform destroy
```
**What it does:**
- Shows resources to be destroyed
- Prompts for confirmation
- Deletes all managed resources
- Updates state file

---

## Typical Directory Structure

```
project/
├── main.tf              # Primary configuration
├── variables.tf         # Input variable definitions
├── outputs.tf          # Output value definitions
├── terraform.tfvars    # Variable values
├── terraform.tfstate   # Current state (generated)
├── .terraform/         # Provider plugins (generated)
├── .terraform.lock.hcl # Provider versions lock (generated)
└── README.md           # Documentation
```

---

## Configuration File Basics

### main.tf - Provider & Resources
```hcl
terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_instance" "example" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t2.micro"
  
  tags = {
    Name = "MyInstance"
  }
}
```

### variables.tf - Input Variables
```hcl
variable "instance_type" {
  type        = string
  default     = "t2.micro"
  description = "EC2 instance type"
}

variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Must be 'dev' or 'prod'"
  }
}
```

### terraform.tfvars - Variable Values
```hcl
instance_type = "t2.small"
environment   = "prod"
```

### outputs.tf - Output Values
```hcl
output "instance_id" {
  value = aws_instance.example.id
}

output "public_ip" {
  value = aws_instance.example.public_ip
}
```

---

## Key Terraform Commands Summary

| Command | Purpose | Requires State |
|---------|---------|---|
| `terraform init` | Initialize working directory | No |
| `terraform fmt` | Format code | No |
| `terraform validate` | Validate syntax | No |
| `terraform plan` | Show what will change | Yes* |
| `terraform apply` | Apply changes | Yes* |
| `terraform destroy` | Destroy resources | Yes |
| `terraform show` | Display current state | Yes |
| `terraform state list` | List resources in state | Yes |
| `terraform output` | Display output values | Yes |
| `terraform import` | Import existing resources | Yes |

*Requires cloud provider credentials configured

---

## Important Concepts

### State Management
- **Local State**: Stored in `terraform.tfstate` (default)
- **Remote State**: Stored in S3, Terraform Cloud, etc. (recommended for teams)
- Always backup state files

### Local State Management

When using the default local backend (the common approach for single-developer or learning environments), Terraform stores the state file on disk as `terraform.tfstate`. Add the following best practices and commands to manage local state safely:

```bash
# Configure an explicit local backend (optional)
cat <<EOF > backend-local.tf
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}
EOF

# Back up current state (recommended before manual edits)
cp terraform.tfstate terraform.tfstate.backup
tar -czf state-backup-$(date +%F).tgz terraform.tfstate terraform.tfstate.backup

# Retrieve state (human-readable JSON) for inspection
terraform state pull > state.json

# List resources tracked in local state
terraform state list

# Show details for a resource in state
terraform state show aws_instance.example

# Move or remove resources from state (use with care)
terraform state mv <SOURCE> <DESTINATION>
terraform state rm <ADDRESS>

# Import an existing resource into local state
terraform import aws_instance.example i-0123456789abcdef0

# Workspaces (create separate state files for different workspaces)
terraform workspace list
terraform workspace new dev
terraform workspace select dev
```

Notes & best practices:
- Keep `terraform.tfstate` out of version control (see `.gitignore` already included).
- Protect the file via filesystem permissions (e.g., `chmod 600 terraform.tfstate`) and encrypt or secure the host if it contains secrets.
- Local backends do NOT provide automatic state locking — avoid concurrent `apply` operations. For team collaboration, use a remote backend (S3 + DynamoDB locking, Terraform Cloud, etc.).
- Regularly create timestamped backups and store them off-host (S3, secure storage) if you need recovery options.
- If you later migrate to a remote backend, use `terraform init -migrate-state` and follow the migration prompts.


### Variables & Interpolation
```hcl
# Reference other resources
ami = aws_instance.example.id

# Use variables
instance_type = var.instance_type

# Use locals
locals {
  common_tags = {
    Environment = var.environment
  }
}
```

### Dependencies
- Terraform automatically determines dependencies
- Use `depends_on` for implicit dependencies
- Resources referenced in other resources have automatic dependencies

### Variables Loading Order
1. Environment variables (`TF_VAR_<variable_name>`)
2. `terraform.tfvars`
3. `terraform.tfvars.json`
4. `*.tfvars` files (in order)
5. Command-line flags (`-var`)

---

## Best Practices

✅ **DO:**
- Use version constraints for providers
- Store state remotely for team collaboration
- Use `.gitignore` to exclude sensitive files
- Organize code with multiple `.tf` files
- Add descriptions to variables and outputs
- Validate before applying
- Keep state files secure and backed up

❌ **DON'T:**
- Manually edit `.tfstate` files
- Store credentials in `.tf` files
- Skip `terraform plan` before `apply`
- Use wildcards in variable names
- Mix local and remote state
- Store state in version control

---

## Git Ignore Configuration

```gitignore
# Terraform files
*.tfstate
*.tfstate.*
.terraform/
.terraform.lock.hcl
*.tfvars
*.tfvars.json

# IDE
.vscode/
.idea/

# OS
.DS_Store
```

---

## Workflow Example

```bash
# 1. Clone/setup
git clone <repo>
cd terraform-project

# 2. Initialize
terraform init

# 3. Check configuration
terraform fmt
terraform validate

# 4. Plan changes
terraform plan -out=tfplan

# 5. Review plan
cat tfplan

# 6. Apply if approved
terraform apply tfplan

# 7. Verify
terraform show
terraform output

# 8. Cleanup
terraform destroy
```

---

## Detailed Command Examples

Use these explicit command examples when working through a typical workflow.

```bash
# Initialize working directory (download providers, configure backend)
terraform init
terraform init -backend-config="bucket=my-terraform-state" -backend-config="region=us-east-1"

# Format and validate
terraform fmt -recursive
terraform validate

# Create an execution plan (safe, no changes applied)
terraform plan -out=tfplan                # save binary plan file
terraform plan -var 'instance_type=t2.small'
terraform plan -var-file=prod.tfvars

# Inspect a saved plan
terraform show tfplan                     # human-readable
terraform show -json tfplan               # JSON output

# Apply changes
terraform apply tfplan                    # apply saved plan
terraform apply -auto-approve            # apply without interactive prompt
terraform apply -var 'environment=prod'  # override variable on the CLI

# Destroy resources
terraform destroy                         # interactive confirmation
terraform destroy -auto-approve          # non-interactive

# State and resource inspection
terraform state list
terraform state show aws_instance.example
terraform output                          # show outputs
terraform output -json                    # machine-readable outputs

# Import an existing resource into state
terraform import aws_instance.example i-0123456789abcdef0

# Provider and plugin troubleshooting
terraform providers                      # list required providers
terraform providers mirror ./plugin-cache  # advanced: mirror provider plugins

# Useful flags
# -var, -var-file: supply variables
# -lock-timeout: wait for state lock
# -parallelism=N: limit concurrent operations
``` 

---

## Common Troubleshooting

| Issue | Solution |
|-------|----------|
| Credentials not found | Configure AWS CLI, env vars, or provider block |
| State lock error | Previous operation didn't complete; check `.terraform` |
| Plan shows unwanted changes | Compare `.tf` files with actual resources |
| Destroy asks for confirmation | Use `-auto-approve` flag (carefully!) |

---

## Resources

- **Official Docs**: https://www.terraform.io/docs
- **Registry**: https://registry.terraform.io (providers & modules)
- **Language Reference**: https://www.terraform.io/language
