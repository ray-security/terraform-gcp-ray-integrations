variable "project_id" {
  description = "ID of the project the service account is created in"
  type        = string
  nullable    = false

  validation {
    condition     = can(regex(local.project_id_pattern, var.project_id))
    error_message = "project_id must be a Google Cloud project ID, not a project name or number."
  }
}

variable "project_ids" {
  description = "IDs of the projects whose buckets Ray Security may read"
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.project_ids) > 0
    error_message = "project_ids needs at least one project."
  }

  validation {
    condition     = alltrue([for id in var.project_ids : can(regex(local.project_id_pattern, id))])
    error_message = "project_ids takes Google Cloud project IDs, not project names or numbers."
  }
}

variable "trusted_identities" {
  description = "Your Ray Security collectors, as shown on the setup screen. Only they can act as the service account"
  type        = list(string)
  nullable    = false
}

variable "enable_gcs" {
  description = "Let the service account read Cloud Storage in project_ids"
  type        = bool
  default     = true
  nullable    = false
}

variable "gcs_bucket_names" {
  description = "Buckets in project_ids whose files Ray Security may read. Empty means all buckets"
  type        = list(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for bucket in var.gcs_bucket_names : can(regex("^[a-z0-9][a-z0-9._-]{1,220}[a-z0-9]$", bucket))])
    error_message = "gcs_bucket_names takes plain bucket names, without gs://, paths or wildcards."
  }
}

variable "enable_access_logs" {
  description = "Let Ray Security read who opened or changed files. This opens every log in project_ids"
  type        = bool
  default     = true
  nullable    = false
}
