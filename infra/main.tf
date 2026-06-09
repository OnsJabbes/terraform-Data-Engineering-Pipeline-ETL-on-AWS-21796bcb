
# ─────────────────────────────────────────────────────────────────────────────
# Remote backend — state stored in S3, locking via DynamoDB
# (Provisioned by the bootstrap/ folder)
# ─────────────────────────────────────────────────────────────────────────────
terraform {
  backend "s3" {
    bucket         = "tfstate-data-engineering-pipeline-etl-on-aws-89sphqns"
    key            = "infra/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "tflock-data-engineering-pipeline-etl-on-aws-89sphqns"
    encrypt        = true
  }
}

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_region" "current" {}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_subnet" "default" {
  for_each = toset(data.aws_subnets.default.ids)
  id       = each.value
}

resource "random_string" "suffix" {
  length  = 17
  special = false
  upper   = false
}

locals {
  suffix               = random_string.suffix.result
  scripts_bucket_name  = "${var.scripts_bucket_base_name}-${local.suffix}"
  data_bucket_name     = "${var.data_bucket_base_name}-${local.suffix}"
  glue_job1_name       = "${var.glue_job1_base_name}-${local.suffix}"
  glue_job2_name       = "${var.glue_job2_base_name}-${local.suffix}"
  glue_job3_name       = "${var.glue_job3_base_name}-${local.suffix}"
  glue_job4_name       = "${var.glue_job4_base_name}-${local.suffix}"
  rds_identifier       = "${var.rds_instance_base_name}-${local.suffix}"
  test_script_key      = "scripts/test_glue_script.py"
  glue_job1_script_key = "scripts/glue_job1_test.py"
  glue_job2_script_key = "scripts/glue_job2_test.py"
  glue_job3_script_key = "scripts/glue_job3_test.py"
  glue_job4_script_key = "scripts/glue_job4_test.py"
}

resource "aws_s3_bucket" "scripts" {
  bucket        = local.scripts_bucket_name
  force_destroy = true
}

resource "aws_s3_bucket" "data" {
  bucket        = local.data_bucket_name
  force_destroy = true
}

resource "aws_s3_bucket_versioning" "scripts" {
  bucket = aws_s3_bucket.scripts.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_object" "glue_test_script" {
  bucket       = aws_s3_bucket.scripts.id
  key          = local.test_script_key
  content      = <<EOF
print("Hello from TEST script")
EOF
  content_type = "text/x-python"
}

resource "local_file" "glue_job1_py" {
  filename = "${path.module}/glue_job1_test.py"
  content  = <<EOF
import sys
print("Hello from Glue Job 1 TEST script")
EOF
}

data "archive_file" "glue_job1_zip" {
  type        = "zip"
  source_file = local_file.glue_job1_py.filename
  output_path = "${path.module}/glue_job1_test.zip"
}

resource "aws_s3_object" "glue_job1_zip" {
  bucket = aws_s3_bucket.scripts.id
  key    = "artifacts/glue_job1_test.zip"
  source = data.archive_file.glue_job1_zip.output_path
}

resource "local_file" "glue_job2_py" {
  filename = "${path.module}/glue_job2_test.py"
  content  = <<EOF
import sys
print("Hello from Glue Job 2 TEST script")
EOF
}

data "archive_file" "glue_job2_zip" {
  type        = "zip"
  source_file = local_file.glue_job2_py.filename
  output_path = "${path.module}/glue_job2_test.zip"
}

resource "aws_s3_object" "glue_job2_zip" {
  bucket = aws_s3_bucket.scripts.id
  key    = "artifacts/glue_job2_test.zip"
  source = data.archive_file.glue_job2_zip.output_path
}

resource "local_file" "glue_job3_py" {
  filename = "${path.module}/glue_job3_test.py"
  content  = <<EOF
import sys
print("Hello from Glue Job 3 TEST script")
EOF
}

data "archive_file" "glue_job3_zip" {
  type        = "zip"
  source_file = local_file.glue_job3_py.filename
  output_path = "${path.module}/glue_job3_test.zip"
}

resource "aws_s3_object" "glue_job3_zip" {
  bucket = aws_s3_bucket.scripts.id
  key    = "artifacts/glue_job3_test.zip"
  source = data.archive_file.glue_job3_zip.output_path
}

resource "local_file" "glue_job4_py" {
  filename = "${path.module}/glue_job4_test.py"
  content  = <<EOF
import sys
print("Hello from Glue Job 4 TEST script")
EOF
}

data "archive_file" "glue_job4_zip" {
  type        = "zip"
  source_file = local_file.glue_job4_py.filename
  output_path = "${path.module}/glue_job4_test.zip"
}

resource "aws_s3_object" "glue_job4_zip" {
  bucket = aws_s3_bucket.scripts.id
  key    = "artifacts/glue_job4_test.zip"
  source = data.archive_file.glue_job4_zip.output_path
}

resource "aws_iam_role" "glue" {
  name = "glue-role-${local.suffix}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "glue.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy_attachment" "glue_admin" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_security_group" "rds" {
  name        = "rds-sg-${local.suffix}"
  description = "Open RDS access for Glue testing"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_subnet_group" "rds" {
  name       = "rds-subnet-group-${local.suffix}"
  subnet_ids = data.aws_subnets.default.ids
}

resource "aws_db_instance" "postgres" {
  identifier                  = local.rds_identifier
  engine                      = "postgres"
  engine_version              = var.rds_engine_version
  instance_class              = var.rds_instance_class
  allocated_storage           = var.rds_allocated_storage
  db_name                     = var.rds_db_name
  username                    = var.rds_username
  manage_master_user_password = true
  publicly_accessible         = true
  skip_final_snapshot         = true
  deletion_protection         = false
  multi_az                    = false
  storage_encrypted           = true
  db_subnet_group_name        = aws_db_subnet_group.rds.name
  vpc_security_group_ids      = [aws_security_group.rds.id]
  backup_retention_period     = 7
  auto_minor_version_upgrade  = true
  apply_immediately           = true
}

resource "aws_iam_role" "glue_rds_access" {
  name = "glue-rds-access-role-${local.suffix}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "glue.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "glue_rds_service" {
  role       = aws_iam_role.glue_rds_access.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

resource "aws_iam_role_policy_attachment" "glue_rds_admin" {
  role       = aws_iam_role.glue_rds_access.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_glue_job" "job1" {
  name     = local.glue_job1_name
  role_arn = aws_iam_role.glue.arn

  command {
    name            = "glueetl"
    python_version  = "3"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job1_zip.key}"
  }

  default_arguments = {
    "--TempDir"                          = "s3://${aws_s3_bucket.data.bucket}/temp/job1/"
    "--job-bookmark-option"              = "job-bookmark-enable"
    "--S3_INPUT_PATH"                    = "s3://${aws_s3_bucket.data.bucket}/input/"
    "--S3_OUTPUT_PATH"                   = "s3://${aws_s3_bucket.data.bucket}/staging/job1/"
    "--extra-py-files"                   = ""
    "--enable-metrics"                   = ""
    "--enable-continuous-cloudwatch-log" = "true"
  }

  glue_version      = "4.0"
  number_of_workers = 2
  worker_type       = "G.1X"
  max_retries       = 0
}

resource "aws_glue_job" "job2" {
  name     = local.glue_job2_name
  role_arn = aws_iam_role.glue.arn

  command {
    name            = "glueetl"
    python_version  = "3"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job2_zip.key}"
  }

  default_arguments = {
    "--TempDir"                          = "s3://${aws_s3_bucket.data.bucket}/temp/job2/"
    "--S3_INPUT_PATH"                    = "s3://${aws_s3_bucket.data.bucket}/staging/job1/"
    "--S3_OUTPUT_PATH"                   = "s3://${aws_s3_bucket.data.bucket}/staging/job2/"
    "--enable-metrics"                   = ""
    "--enable-continuous-cloudwatch-log" = "true"
  }

  glue_version      = "4.0"
  number_of_workers = 2
  worker_type       = "G.1X"
  max_retries       = 0
}

resource "aws_glue_job" "job3" {
  name     = local.glue_job3_name
  role_arn = aws_iam_role.glue_rds_access.arn

  command {
    name            = "glueetl"
    python_version  = "3"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job3_zip.key}"
  }

  default_arguments = {
    "--TempDir"                          = "s3://${aws_s3_bucket.data.bucket}/temp/job3/"
    "--S3_INPUT_PATH"                    = "s3://${aws_s3_bucket.data.bucket}/staging/job2/"
    "--JDBC_CONNECTION_URL"              = "jdbc:postgresql://${aws_db_instance.postgres.address}:${aws_db_instance.postgres.port}/${aws_db_instance.postgres.db_name}"
    "--JDBC_USERNAME"                    = aws_db_instance.postgres.username
    "--JDBC_PASSWORD"                    = var.rds_password
    "--enable-metrics"                   = ""
    "--enable-continuous-cloudwatch-log" = "true"
  }

  glue_version      = "4.0"
  number_of_workers = 2
  worker_type       = "G.1X"
  max_retries       = 0
}

resource "aws_glue_job" "job4" {
  name     = local.glue_job4_name
  role_arn = aws_iam_role.glue_rds_access.arn

  command {
    name            = "glueetl"
    python_version  = "3"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/${aws_s3_object.glue_job4_zip.key}"
  }

  default_arguments = {
    "--TempDir"                          = "s3://${aws_s3_bucket.data.bucket}/temp/job4/"
    "--S3_INPUT_PATH"                    = "s3://${aws_s3_bucket.data.bucket}/output/"
    "--JDBC_CONNECTION_URL"              = "jdbc:postgresql://${aws_db_instance.postgres.address}:${aws_db_instance.postgres.port}/${aws_db_instance.postgres.db_name}"
    "--JDBC_USERNAME"                    = aws_db_instance.postgres.username
    "--JDBC_PASSWORD"                    = var.rds_password
    "--enable-metrics"                   = ""
    "--enable-continuous-cloudwatch-log" = "true"
  }

  glue_version      = "4.0"
  number_of_workers = 2
  worker_type       = "G.1X"
  max_retries       = 0
}
