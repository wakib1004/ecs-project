variable "alb_alias" {
  type = string
  description = "Custom domain name pointing to the Application Load Balancer"
}

variable "ttl" {
  type = number
  description = "The TTL of the record" # WHAT RECORD
  default = 60
}

variable "route53_zone_id" {
  type = string
  description = "ID of the Route53 hosted zone"
}