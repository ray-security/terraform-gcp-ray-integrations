# Ray Security Google Cloud integration.
# Copy the values from the Ray Security setup screen, then run: terraform init && terraform apply
# See ../../README.md for the step-by-step guide.

terraform {
  required_version = ">= 1.11.0"
}

provider "google" {
  project = "my-project-id"
}

module "ray_security" {
  # Downloaded this repository? Keep "../../".
  # Writing your own main.tf? Use source = "ray-security/ray-integrations/google" and version = "~> 1.0".
  source = "../../"

  # The project the reader account is created in.
  project_id = "my-project-id"

  # The projects Ray Security may read.
  project_ids = ["my-project-id", "my-other-project-id"]

  # Your Ray Security collectors. Only they can act as the reader account.
  trusted_identities = [
    "principal://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/ray-project-id.svc.id.goog/subject/ns/my-collector/sa/wiper",
  ]
}

output "service_account_email" {
  value = module.ray_security.service_account_email
}
