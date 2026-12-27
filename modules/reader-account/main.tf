locals {
  # Google counts the reader account's calls in the project that holds the account
  services = [
    "cloudidentity.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "storage.googleapis.com",
  ]
}

resource "google_project_service" "this" {
  for_each = toset(local.services)

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

resource "google_service_account" "this" {
  project      = var.project_id
  account_id   = var.account_id
  display_name = "Ray Security"
  description  = "Read-only access for Ray Security, managed by Terraform"

  depends_on = [google_project_service.this]
}

# Authoritative, so an identity added by hand is removed on the next apply
resource "google_service_account_iam_binding" "trust" {
  service_account_id = google_service_account.this.name
  role               = "roles/iam.workloadIdentityUser"
  members            = var.trusted_identities
}
