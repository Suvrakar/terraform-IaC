output "vpc_id" {
  value = module.vpc.vpc_id
}

output "instance_id" {
  value = module.ec2.instance_id
}

output "instance_public_ip" {
  value = module.ec2.public_ip
}

output "s3_bucket_id" {
  value = module.s3.bucket_id
}

output "rds_endpoint" {
  value = module.rds.db_endpoint
}
