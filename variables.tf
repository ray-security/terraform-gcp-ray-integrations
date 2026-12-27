variable "project_id" {
  description = "ID of the project the reader account is created in. The Ray Security setup screen uses the first project you listed"
  type        = string
  nullable    = false

  validation {
    condition     = can(regex(local.project_id_pattern, var.project_id))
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
    condition     = alltrue([for id in var.project_ids : can(regex(local.project_id_pattern, id))])
    error_message = "project_ids takes Google Cloud project IDs, not project names or numbers."
  }
}

variable "trusted_identities" {
  description = "Your Ray Security collectors, as shown on the Ray Security setup screen. Only they can act as the reader account"
  type        = list(string)
  nullable    = false
}

variable "enable_gcs" {
  description = "Let the reader account read Cloud Storage in project_ids"
  type        = bool
  default     = true
  nullable    = false
}
