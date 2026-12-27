module "reader_account" {
  source = "./modules/reader-account"

  project_id         = var.project_id
  trusted_identities = var.trusted_identities
}

module "gcs_access" {
  source = "./modules/gcs-access"
  count  = var.enable_gcs ? 1 : 0

  project_ids = var.project_ids
  member      = module.reader_account.member
}
