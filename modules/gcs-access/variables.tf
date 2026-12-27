variable "project_ids" {
  description = "IDs of the projects whose buckets are read"
  type        = list(string)
}

variable "member" {
  description = "The reader account, as an IAM member"
  type        = string
}
