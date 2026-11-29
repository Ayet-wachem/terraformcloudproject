output "bucket_name" {
  description = "Nom du bucket S3"
  value       = aws_s3_bucket.assets.id
}
