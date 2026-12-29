# Copy this file into an empty folder, or take the filled-in one from the Ray Security setup screen.

provider "google" {
  project = "my-project-id"
}

module "ray_security" {
  source  = "ray-security/ray-integrations/google"
  version = "~> 1.0"

  # The service account is created here
  project_id = "my-project-id"

  # Ray Security reads buckets in these projects only
  project_ids = ["my-project-id", "my-other-project-id"]

  # Your collectors, from the setup screen
  trusted_identities = [
    "principal://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/ray-project-id.svc.id.goog/subject/ns/my-collector/sa/wiper",
  ]

  # Open the files of these buckets only (default: every bucket in project_ids)
  # gcs_bucket_names = ["my-data-bucket", "my-reports-bucket"]

  # Do not let Ray Security read the projects' logs; file activity stays empty
  # enable_access_logs = false
}

output "service_account_email" {
  value = module.ray_security.service_account_email
}
