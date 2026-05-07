locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

module "vpc" {
  source     = "../../modules/vpc"
  name       = "${var.project_name}-${var.environment}-vpc"
  cidr_block = var.vpc_cidr
  tags       = local.common_tags
}

module "ec2" {
  source        = "../../modules/ec2"
  name          = "${var.project_name}-${var.environment}-app"
  ami_id        = var.ami_id
  instance_type = var.instance_type
  tags          = local.common_tags
}

module "s3" {
  source        = "../../modules/s3"
  bucket_name   = var.s3_bucket_name
  force_destroy = var.s3_force_destroy
  tags          = local.common_tags
}

module "rds" {
  source              = "../../modules/rds"
  identifier          = "${var.project_name}-${var.environment}-db"
  db_name             = var.db_name
  username            = var.db_username
  instance_class      = var.db_instance_class
  allocated_storage   = var.db_allocated_storage
  publicly_accessible = var.db_publicly_accessible
  tags                = local.common_tags
  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.private_subnet_ids
  allowed_cidr        = var.vpc_cidr
}
