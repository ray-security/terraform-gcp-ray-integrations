output "grants" {
  description = "The roles granted, each with its project and member"
  value       = [for grant in google_project_iam_member.this : { project = grant.project, role = grant.role, member = grant.member }]
}
