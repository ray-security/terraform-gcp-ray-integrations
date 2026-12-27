variable "project_id" {
  description = "ID of the project the reader account is created in. The Ray Security setup screen uses the first project you listed"
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^([a-z0-9][a-z0-9.-]*\\.[a-z]{2,}:)?[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be a Google Cloud project ID, not a project name or number."
  }
}

variable "project_ids" {
  description = "IDs of the projects Ray Security may read"
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.project_ids) > 0
    error_message = "project_ids needs at least one project."
  }

  validation {
    condition     = alltrue([for id in var.project_ids : can(regex("^([a-z0-9][a-z0-9.-]*\\.[a-z]{2,}:)?[a-z][a-z0-9-]{4,28}[a-z0-9]$", id))])
    error_message = "project_ids takes Google Cloud project IDs, not project names or numbers."
  }
}

variable "trusted_identities" {
  description = "Your Ray Security collectors, as shown on the Ray Security setup screen. Only they can act as the reader account"
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.trusted_identities) > 0
    error_message = "trusted_identities needs at least one identity: copy them from the Ray Security setup screen."
  }

  validation {
    condition     = alltrue([for identity in var.trusted_identities : can(regex("^principal://iam\\.googleapis\\.com/projects/[0-9]+/locations/global/workloadIdentityPools/[^/*]+/subject/[^*]+$", identity))])
    error_message = "trusted_identities takes single identities that start with principal://iam.googleapis.com/, as shown on the Ray Security setup screen. Groups of identities, such as principalSet:// or allUsers, are refused."
  }
}

variable "enable_gcs" {
  description = "Let the reader account read Cloud Storage in project_ids"
  type        = bool
  default     = true
  nullable    = false
}
