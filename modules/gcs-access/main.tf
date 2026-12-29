locals {
  roles = [
    "roles/iam.securityReviewer",
    "roles/iam.viewer",
    "roles/logging.privateLogViewer",
    "roles/orgpolicy.policyViewer",
    "roles/serviceusage.serviceUsageConsumer",
    "roles/storage.bucketViewer",
    "roles/storage.objectViewer",
  ]

  grants = {
    for grant in setproduct(toset(var.project_ids), local.roles) :
    "${grant[0]}/${grant[1]}" => { project = grant[0], role = grant[1] }
  }
}

# Logs are read on the quota of the project they belong to
resource "google_project_service" "logging" {
  for_each = toset(var.project_ids)

  project            = each.value
  service            = "logging.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_iam_member" "this" {
  for_each = local.grants

  project = each.value.project
  role    = each.value.role
  member  = var.member
}
