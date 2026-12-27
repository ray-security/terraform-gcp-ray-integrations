output "grants" {
  description = "The roles granted, each with its project"
  value       = [for grant in google_project_iam_member.this : { project = grant.project, role = grant.role }]
}
