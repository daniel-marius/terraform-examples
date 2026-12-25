output "static_website_endpoint" {
  value       = "https://${aws_cloudfront_distribution.static_website.domain_name}"
  description = "The HTTPS endpoint for the static website"
}