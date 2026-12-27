variable "project_id" {
  description = "ID of the project the account is created in"
  type        = string
}

variable "account_id" {
  description = "Name of the account, the part of its email before the @"
  type        = string
  default     = "ray-security"
}

variable "trusted_identities" {
  description = "Identities that may act as the account"
  type        = list(string)
}
