locals {
  # Google counts the service account's calls in the project that holds it
  services = [
    "cloudidentity.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "orgpolicy.googleapis.com",
    "storage.googleapis.com",
  ]
}
