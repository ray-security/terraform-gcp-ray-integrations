variable "project_ids" {
  description = "IDs of the projects whose buckets are read"
  type        = list(string)
}

variable "bucket_names" {
  description = "Buckets whose files may be read. Empty means every bucket in project_ids"
  type        = list(string)
  default     = []
}

variable "enable_access_logs" {
  description = "Allow reading the projects' logs"
  type        = bool
  default     = true
}

variable "member" {
  description = "The service account, as an IAM member"
  type        = string
}
