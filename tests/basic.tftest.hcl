mock_provider "google" {
  mock_resource "google_service_account" {
    defaults = {
      name = "projects/example.com:acme-data/serviceAccounts/ray-security@acme-data.example.com.iam.gserviceaccount.com"
    }
  }
}

variables {
  project_id         = "example.com:acme-data"
  project_ids        = ["acme-logs", "example.com:acme-files"]
  trusted_identities = ["principal://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/ray.svc.id.goog/subject/ns/acme/sa/wiper"]
}

run "only_the_account_gets_the_read_roles_on_the_listed_projects" {
  assert {
    condition = toset([for grant in module.gcs_access[0].grants : join(" ", [grant.project, grant.role, grant.member])]) == toset([
      for pair in setproduct(var.project_ids, [
        "roles/iam.securityReviewer",
        "roles/iam.viewer",
        "roles/logging.privateLogViewer",
        "roles/orgpolicy.policyViewer",
        "roles/serviceusage.serviceUsageConsumer",
        "roles/storage.bucketViewer",
        "roles/storage.objectViewer",
      ]) : "${pair[0]} ${pair[1]} serviceAccount:ray-security@acme-data.example.com.iam.gserviceaccount.com"
    ])
    error_message = "the account, and no one else, must get the seven read roles on each listed project"
  }

  assert {
    condition     = output.service_account_email == "ray-security@acme-data.example.com.iam.gserviceaccount.com"
    error_message = "the email must be the one Google gave the account"
  }
}

run "gcs_switched_off" {
  variables {
    enable_gcs = false
  }

  assert {
    condition     = length(module.gcs_access) == 0
    error_message = "enable_gcs = false must grant nothing"
  }
}

run "only_the_listed_identities_act_as_the_account" {
  module {
    source = "./modules/reader-account"
  }

  assert {
    condition     = google_service_account_iam_binding.trust.role == "roles/iam.workloadIdentityUser" && toset(google_service_account_iam_binding.trust.members) == toset(var.trusted_identities)
    error_message = "the trust must let the listed identities, and no other, get tokens and nothing more"
  }
}

run "a_whole_pool_is_refused" {
  command = plan

  module {
    source = "./modules/reader-account"
  }

  variables {
    trusted_identities = ["principalSet://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/ray.svc.id.goog/*"]
  }

  expect_failures = [var.trusted_identities]
}

run "project_numbers_are_refused" {
  command = plan

  variables {
    project_id  = "123456789012"
    project_ids = ["acme-logs", "123456789012"]
  }

  expect_failures = [var.project_id, var.project_ids]
}

run "the_account_project_gets_its_apis_and_keeps_them" {
  module {
    source = "./modules/reader-account"
  }

  assert {
    condition = toset([for service in google_project_service.this : "${service.project} ${service.service}"]) == toset([
      for api in ["cloudidentity", "cloudresourcemanager", "iam", "iamcredentials", "orgpolicy", "storage"] : "${var.project_id} ${api}.googleapis.com"
    ])
    error_message = "the project that holds the account needs the five APIs the account calls"
  }

  assert {
    condition     = google_service_account.this.project == var.project_id
    error_message = "the account must be created in project_id"
  }

  assert {
    condition     = alltrue([for service in google_project_service.this : service.disable_on_destroy == false])
    error_message = "terraform destroy must not turn off APIs the customer uses"
  }
}

run "every_listed_project_gets_logging_and_keeps_it" {
  module {
    source = "./modules/gcs-access"
  }

  variables {
    member = "serviceAccount:ray-security@acme-data.iam.gserviceaccount.com"
  }

  assert {
    condition     = toset([for service in google_project_service.logging : service.project]) == toset(var.project_ids)
    error_message = "logs are read on the quota of each project, so each needs the API"
  }

  assert {
    condition     = alltrue([for service in google_project_service.logging : service.disable_on_destroy == false])
    error_message = "terraform destroy must not turn off APIs the customer uses"
  }
}
