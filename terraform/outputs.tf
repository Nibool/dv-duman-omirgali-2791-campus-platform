output "url" {
  description = "Application URL"
  value       = "http://${aws_eip.node.public_ip}"
}
output "instance_id" {
  description = "Connect with SSM Session Manager"
  value       = aws_instance.node.id
}
output "ecr_url" {
  description = "Image repository"
  value       = aws_ecr_repository.app.repository_url
}
output "buckets" {
  description = "Backup and file buckets"
  value       = [for b in aws_s3_bucket.b : b.bucket]
}
output "vpc" {
  description = "VPC and subnets"
  value = {
    vpc     = aws_vpc.main.cidr_block
    public  = aws_subnet.public.cidr_block
    private = aws_subnet.private.cidr_block
  }
}
