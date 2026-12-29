module "service_account" {
  source = "./modules/service-account"

  project_id         = var.project_id
  trusted_identities = var.trusted_identities
}

module "gcs" {
  source = "./modules/gcs"
  count  = var.enable_gcs ? 1 : 0

  project_ids        = var.project_ids
  bucket_names       = var.gcs_bucket_names
  enable_access_logs = var.enable_access_logs
  member             = module.service_account.member

  # The APIs must be on before the custom roles are created
  depends_on = [module.service_account]
}
