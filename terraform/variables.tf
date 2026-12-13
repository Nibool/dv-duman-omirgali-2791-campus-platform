variable "region" {
  description = "AWS region (Learner Lab: us-east-1)"
  default     = "us-east-1"
}
variable "prefix" {
  description = "Variant resource prefix"
  default     = "dv-duman-omirgali-2791"
}
variable "vpc_cidr" {
  description = "Variant VPC CIDR"
  default     = "10.48.0.0/16"
}
variable "instance_type" {
  description = "k3s node size"
  default     = "t3.large"
}
variable "instance_profile" {
  description = "Existing instance profile (Learner Lab)"
  default     = "LabInstanceProfile"
}
variable "backup_retention_days" {
  description = "Variant backup retention"
  default     = 14
}
variable "github_repo" {
  description = "owner/name of your public repository"
  type        = string
}
variable "app_owner" {
  description = "Shown on the app home page"
  default     = "Omirgali Duman"
}
