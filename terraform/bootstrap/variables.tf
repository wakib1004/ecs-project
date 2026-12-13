variable "region" {
  type = string
  description = "The region the AWS Provider is configured with"
}

variable "bucket_name" {
  type = string
  description = "Name of the S3 bucket"
}

variable "status" {
  type = string
  description = "Versioning state of the bucket."
  default = "Enabled"
}

