output "grants" {
  description = "The roles granted, each with the project or bucket it is on and its member"
  value = concat(
    [for grant in google_project_iam_member.custom : { resource = grant.project, role = grant.role, member = grant.member }],
    [for grant in google_project_iam_member.predefined : { resource = grant.project, role = grant.role, member = grant.member }],
    [for grant in google_storage_bucket_iam_member.this : { resource = grant.bucket, role = grant.role, member = grant.member }],
  )
}
