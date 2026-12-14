output "acm_certificate_validation_arn" {
  description = "ARN of the validated ACM certificate"
  value = aws_acm_certificate_validation.main.certificate_arn
}