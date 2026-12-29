output "email" {
  description = "Email of the account"
  # The provider guesses a wrong email for a domain-scoped project until the account exists
  value = basename(google_service_account.this.name)
}

output "member" {
  description = "The account as an IAM member"
  value       = "serviceAccount:${basename(google_service_account.this.name)}"
}
