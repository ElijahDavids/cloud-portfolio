resource "aws_cloudfront_function" "url_rewrite" {
  name    = "portfolio-url-rewrite"
  runtime = "cloudfront-js-2.0"
  comment = "Rewrite Astro static page URLs"
  publish = true
  code    = file("${path.module}/functions/url-rewrite.js")
}