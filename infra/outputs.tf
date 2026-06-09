output "random_suffix" {
  value = random_string.suffix.result
}

output "scripts_bucket_name" {
  value = aws_s3_bucket.scripts.bucket
}

output "scripts_bucket_arn" {
  value = aws_s3_bucket.scripts.arn
}

output "scripts_bucket_region" {
  value = data.aws_region.current.name
}

output "scripts_bucket_domain_name" {
  value = aws_s3_bucket.scripts.bucket_domain_name
}

output "scripts_bucket_regional_domain_name" {
  value = aws_s3_bucket.scripts.bucket_regional_domain_name
}

output "data_bucket_name" {
  value = aws_s3_bucket.data.bucket
}

output "data_bucket_arn" {
  value = aws_s3_bucket.data.arn
}

output "data_bucket_region" {
  value = data.aws_region.current.name
}

output "data_bucket_domain_name" {
  value = aws_s3_bucket.data.bucket_domain_name
}

output "data_bucket_regional_domain_name" {
  value = aws_s3_bucket.data.bucket_regional_domain_name
}

output "glue_test_script_s3_uri" {
  value = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_test_script.key}"
}

output "glue_job1_name" {
  value = aws_glue_job.job1.id
}

output "glue_job1_arn" {
  value = aws_glue_job.job1.arn
}

output "glue_job2_name" {
  value = aws_glue_job.job2.id
}

output "glue_job2_arn" {
  value = aws_glue_job.job2.arn
}

output "glue_job3_name" {
  value = aws_glue_job.job3.id
}

output "glue_job3_arn" {
  value = aws_glue_job.job3.arn
}

output "glue_job4_name" {
  value = aws_glue_job.job4.id
}

output "glue_job4_arn" {
  value = aws_glue_job.job4.arn
}

output "glue_role_name" {
  value = aws_iam_role.glue.name
}

output "glue_role_arn" {
  value = aws_iam_role.glue.arn
}

output "glue_rds_role_name" {
  value = aws_iam_role.glue_rds_access.name
}

output "glue_rds_role_arn" {
  value = aws_iam_role.glue_rds_access.arn
}

output "rds_instance_id" {
  value = aws_db_instance.postgres.id
}

output "rds_instance_arn" {
  value = aws_db_instance.postgres.arn
}

output "rds_instance_address" {
  value = aws_db_instance.postgres.address
}

output "rds_instance_endpoint" {
  value = aws_db_instance.postgres.endpoint
}

output "rds_instance_port" {
  value = aws_db_instance.postgres.port
}

output "rds_instance_db_name" {
  value = aws_db_instance.postgres.db_name
}

output "rds_instance_username" {
  value = aws_db_instance.postgres.username
}

output "rds_instance_password" {
  value = var.rds_password
  sensitive = true
}

output "rds_master_user_secret_arn" {
  value = aws_db_instance.postgres.master_user_secret[0].secret_arn
  sensitive = true
}

output "rds_master_user_secret_kms_key_id" {
  value = aws_db_instance.postgres.master_user_secret[0].kms_key_id
  sensitive = true
}

output "rds_security_group_id" {
  value = aws_security_group.rds.id
}

output "rds_security_group_arn" {
  value = aws_security_group.rds.arn
}

output "default_vpc_id" {
  value = data.aws_vpc.default.id
}

output "default_subnet_ids" {
  value = data.aws_subnets.default.ids
}
