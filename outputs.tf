output "service_account_email" {
  description = "Email of the service account. Enter it on the Ray Security setup screen"
  value       = module.service_account.email
}
