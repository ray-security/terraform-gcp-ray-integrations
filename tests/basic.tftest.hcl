mock_provider "google" {
  mock_resource "google_service_account" {
    defaults = {
      name   = "projects/acme-data/serviceAccounts/ray-security@acme-data.iam.gserviceaccount.com"
      email  = "ray-security@acme-data.iam.gserviceaccount.com"
      member = "serviceAccount:ray-security@acme-data.iam.gserviceaccount.com"
    }
  }
}

variables {
  project_id         = "acme-data"
  project_ids        = ["acme-logs", "example.com:acme-files"]
  trusted_identities = ["principal://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/ray.svc.id.goog/subject/ns/acme/sa/wiper"]
}

run "reads_only_the_listed_projects" {
  assert {
    condition     = toset(module.gcs_access[0].grants[*].project) == toset(var.project_ids)
    error_message = "roles must be granted on every listed project and on no other"
  }

  assert {
    condition     = alltrue([for role in module.gcs_access[0].grants[*].role : can(regex("(Viewer|Reviewer|Consumer)$", role))])
    error_message = "every role must be read-only"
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

run "destroy_keeps_the_account_project_apis_on" {
  module {
    source = "./modules/reader-account"
  }

  assert {
    condition     = alltrue([for service in google_project_service.this : service.disable_on_destroy == false])
    error_message = "terraform destroy must not turn off APIs the customer uses"
  }
}

run "destroy_keeps_logging_on" {
  module {
    source = "./modules/gcs-access"
  }

  variables {
    member = "serviceAccount:ray-security@acme-data.iam.gserviceaccount.com"
  }

  assert {
    condition     = alltrue([for service in google_project_service.logging : service.disable_on_destroy == false])
    error_message = "terraform destroy must not turn off APIs the customer uses"
  }
}
