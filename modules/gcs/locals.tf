locals {
  permissions = [
    "iam.denypolicies.get",
    "iam.denypolicies.list",
    "iam.roles.get",
    "iam.serviceAccounts.list",
    "orgpolicy.policy.get",
    "resourcemanager.projects.get",
    "resourcemanager.projects.getIamPolicy",
    "storage.buckets.getIamPolicy",
    "storage.managedFolders.getIamPolicy",
    "storage.objects.getIamPolicy",
  ]

  access_log_permissions = [
    "logging.logEntries.list",
    "logging.privateLogEntries.list",
    "serviceusage.services.use",
  ]

  project_roles = concat(
    ["roles/storage.bucketViewer"],
    length(var.bucket_names) == 0 ? ["roles/storage.objectViewer"] : [],
  )

  project_grants = {
    for grant in setproduct(toset(var.project_ids), local.project_roles) :
    "${grant[0]}/${grant[1]}" => { project = grant[0], role = grant[1] }
  }
}
