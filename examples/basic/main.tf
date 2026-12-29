provider "google" {
  project = "my-project-id"
}

module "ray_security" {
  source  = "ray-security/ray-integrations/google"
  version = "~> 1.0"

  project_id  = "my-project-id"
  project_ids = ["my-project-id", "my-other-project-id"]

  # From the Ray Security setup screen
  trusted_identities = [
    "principal://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/ray-project-id.svc.id.goog/subject/ns/my-collector/sa/wiper",
  ]

  # Optional, see the README
  # gcs_bucket_names   = ["my-data-bucket", "my-reports-bucket"]
  # enable_access_logs = false
}

output "service_account_email" {
  value = module.ray_security.service_account_email
}
