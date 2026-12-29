variable "project_id" {
  description = "ID of the project the account is created in"
  type        = string
}

variable "trusted_identities" {
  description = "Identities that may act as the account"
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.trusted_identities) > 0
    error_message = "trusted_identities needs at least one identity: copy them from the Ray Security setup screen."
  }

  validation {
    condition     = alltrue([for identity in var.trusted_identities : can(regex("^principal://iam\\.googleapis\\.com/projects/[0-9]+/locations/global/workloadIdentityPools/[A-Za-z0-9._:-]+/subject/[A-Za-z0-9._:/-]+$", identity))])
    error_message = "trusted_identities takes single identities that start with principal://iam.googleapis.com/, as shown on the Ray Security setup screen. Groups of identities, such as principalSet:// or allUsers, are refused."
  }
}
