output "service_account_email" {
  description = "Email of the reader account. It goes on the Ray Security setup screen"
  value       = module.reader_account.email
}
