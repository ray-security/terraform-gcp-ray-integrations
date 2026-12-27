terraform {
  required_version = ">= 1.11.0"
}

provider "google" {
  project = "my-project-id"
}

module "ray_security" {
  # In your own main.tf: source = "ray-security/ray-integrations/google", version = "~> 1.0"
  source = "../../"

  project_id  = "my-project-id"
  project_ids = ["my-project-id", "my-other-project-id"]
  trusted_identities = [
    "principal://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/ray-project-id.svc.id.goog/subject/ns/my-collector/sa/wiper",
  ]
}

output "service_account_email" {
  value = module.ray_security.service_account_email
}
