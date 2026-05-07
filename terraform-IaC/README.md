# Terraform Project Scaffold

This is a starter Terraform project with reusable modules and per-environment folders.

## Folder Structure

```text
terraform-project/
├── modules/
│   ├── ec2/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── rds/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── versions.tf
│   ├── s3/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── vpc/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/
    ├── dev/
    │   ├── backend.tf
    │   ├── main.tf
    │   ├── outputs.tf
    │   ├── providers.tf
    │   ├── terraform.tfvars
    │   └── variables.tf
    ├── stage/
    └── prod/
```

## Basic Usage (per environment)

Go into an environment folder (example `dev`):

```bash
cd environments/dev
terraform init
terraform fmt
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output
terraform destroy
```

## Included Resources

- `vpc`: Creates a VPC.
- `ec2`: Creates one EC2 instance.
- `s3`: Creates one S3 bucket with versioning + SSE enabled.
- `rds`: Creates one PostgreSQL RDS instance and generates a random master password.

## Important for S3 and RDS

- **S3**: bucket names must be globally unique — update `s3_bucket_name` in each environment `terraform.tfvars` before `apply`.
- **RDS**: the module creates a Postgres instance and generates a random master password (sensitive) that is stored in the Terraform state — secure your state file.

### Security Group Rules (RDS)

The `rds` module supports configurable inbound (`ingress`) and outbound (`egress`) rules. By default it falls back to:
- ingress: TCP 5432 from `allowed_cidr` (the environment `vpc_cidr` is used by default)
- egress: allow all (0.0.0.0/0)

You can override these by supplying `ingress` / `egress` lists in the environment `terraform.tfvars`.

Example (append to `environments/dev/terraform.tfvars`):

```hcl
ingress = [
    { from_port = 5432, to_port = 5432, protocol = "tcp", cidr_blocks = ["10.10.0.0/16"] },
    { from_port = 22,   to_port = 22,   protocol = "tcp", cidr_blocks = ["203.0.113.4/32"] }
]

egress = [
    { from_port = 0, to_port = 0, protocol = "-1", cidr_blocks = ["10.10.0.0/16"] }
]
```

Recommendation: for stronger security, prefer security-group-to-security-group rules (allow the application SG to access the DB SG) rather than broad CIDR ranges. I can add SG-to-SG support to the module if you want.

## Notes

- This scaffold uses **local backend state** files (`terraform-<env>.tfstate`) for learning.
- For team usage, migrate to a remote backend (S3 + DynamoDB locking or Terraform Cloud).
- Update `terraform.tfvars` values before applying (especially `ami_id` and `s3_bucket_name`).
