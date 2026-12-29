# Logs are read on the quota of the project they belong to
resource "google_project_service" "logging" {
  for_each = var.enable_access_logs ? toset(var.project_ids) : []

  project            = each.value
  service            = "logging.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_iam_custom_role" "this" {
  for_each = toset(var.project_ids)

  project     = each.value
  role_id     = "raySecurityGcs"
  title       = "Ray Security Cloud Storage"
  description = "Who can reach the buckets and who used the files, for Ray Security"
  permissions = concat(local.permissions, var.enable_access_logs ? local.access_log_permissions : [])
}

resource "google_project_iam_member" "custom" {
  for_each = google_project_iam_custom_role.this

  project = each.value.project
  role    = each.value.name
  member  = var.member
}

resource "google_project_iam_member" "predefined" {
  for_each = local.project_grants

  project = each.value.project
  role    = each.value.role
  member  = var.member
}

resource "google_storage_bucket_iam_member" "this" {
  for_each = toset(var.bucket_names)

  bucket = each.value
  role   = "roles/storage.objectViewer"
  member = var.member
}
