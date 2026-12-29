# Ray Security Google Cloud integration

Creates the service account Ray Security uses to scan your Cloud Storage buckets. The account is yours, it can only read,
and it has no key. Only your own Ray Security collectors can act as it, with tokens that last one hour. You run the module
with your own Google credentials; Ray Security never receives them.

## What Ray Security can read

You choose the scope:

| You set | Ray Security opens files in |
|---|---|
| `project_ids` | every bucket in those projects, and no other project |
| `project_ids` and `gcs_bucket_names` | only the buckets you name |

With `gcs_bucket_names`, Ray Security still sees the names, settings and IAM policies of the other buckets in those
projects, but cannot list or open their files.

On each project the module grants only what the scan uses:

| Ray Security needs to | Granted |
|---|---|
| list buckets and their settings | `roles/storage.bucketViewer` |
| list and read files | `roles/storage.objectViewer`, on the project or on each bucket you name |
| show who can reach a bucket or file | custom role `raySecurityGcs`: `storage.buckets.getIamPolicy`, `storage.managedFolders.getIamPolicy`, `storage.objects.getIamPolicy`, `resourcemanager.projects.get`, `resourcemanager.projects.getIamPolicy`, `iam.roles.get`, `iam.serviceAccounts.list` |
| leave out access that a policy blocks | same custom role: `iam.denypolicies.get`, `iam.denypolicies.list`, `orgpolicy.policy.get` |
| show who opened or changed files (`enable_access_logs`) | same custom role: `logging.logEntries.list`, `logging.privateLogEntries.list`, `serviceusage.services.use` |

**Access logs:** the logging permissions open every log in the project; Ray Security queries only the Cloud Storage audit
logs. Set `enable_access_logs = false` to leave them out. The scan still works, and file activity stays empty.

The module also turns on the Google APIs these reads use.

## Install

You need Terraform 1.11 or later (not OpenTofu, whose registry does not have this module) and, on every project, permission
to create custom roles and service accounts, turn on APIs and change IAM, such as Owner.

1. Sign in: `gcloud auth application-default login`. Cloud Shell is signed in already.
2. Save the `main.tf` from the Ray Security setup screen in an empty folder. It looks like
   [`examples/basic/main.tf`](examples/basic/main.tf). To limit the buckets, add `gcs_bucket_names`.
3. Run `terraform init`, then `terraform apply`. Read the plan before you answer `yes`.
4. Enter the `service_account_email` it prints on the setup screen and test the connection. New access can take a few
   minutes to work.

Keep the folder: Terraform needs its state file, `terraform.tfstate`, to change or remove the access later. To share the
state with your team, or if you use Cloud Shell, whose home folder Google deletes after 120 days without use, keep it in a
bucket:

```hcl
terraform {
  backend "gcs" {
    bucket = "my-terraform-state"
    prefix = "ray-security"
  }
}
```

## Optional

**File activity.** Google does not record who opens files until you
[turn on Data Access audit logs](https://docs.cloud.google.com/logging/docs/audit/configure-data-access) for Cloud Storage,
and it charges for storing them. To keep Ray Security's own reads out of that bill, add the service account under
**Exempted principals**.

**Members of Google groups.** A group shows without its members until a Google Workspace super admin gives the service
account the **Groups Reader** admin role.

**Access granted above the projects.** Access, deny policies and principal access boundaries set on a folder or the organization, and
roles your organization defines, count only after an Organization Administrator runs:

```sh
gcloud iam roles create raySecurityGcs --organization ORGANIZATION_ID --title "Ray Security Cloud Storage" \
  --permissions resourcemanager.organizations.get,resourcemanager.organizations.getIamPolicy,resourcemanager.folders.getIamPolicy,iam.roles.get,iam.denypolicies.get,iam.denypolicies.list,iam.principalaccessboundarypolicies.get,iam.principalaccessboundarypolicies.list,iam.principalaccessboundarypolicies.searchPolicyBindings

gcloud organizations add-iam-policy-binding ORGANIZATION_ID \
  --member "serviceAccount:SERVICE_ACCOUNT_EMAIL" \
  --role organizations/ORGANIZATION_ID/roles/raySecurityGcs
```

Without it, a project that uses roles your organization defines shows no access at all, and Ray Security can show access
that Google refuses.

## Update or remove

To add or remove a project or a collector, replace `main.tf` with the new one from the setup screen, then run
`terraform init -upgrade` and `terraform apply`. **Carry over your `gcs_bucket_names`, `enable_access_logs` and `backend`
settings first.** Without `gcs_bucket_names`, Ray Security can read every bucket in the projects.

Before you delete a project in Google Cloud, remove it from `main.tf` and apply.

`terraform destroy` removes the service account and everything the module granted. It leaves the Google APIs on, because
other software may use them. Remove the optional organization role yourself. Google keeps a deleted custom role's name for
up to 44 days, so a new install in the same project can fail between day 7 and day 44.

## Troubleshooting

| Message | Fix |
|---|---|
| `API has not been used in project ... or it is disabled` | The API was turned on moments ago. Wait a few minutes and apply again |
| `One or more users named in the policy do not belong to a permitted customer` | Your organization limits which domains get access. Allow Ray Security's organization in that policy; ask Ray Security for its ID |
| `Service account ray-security already exists` | If another Ray Security integration uses it, set another project as `project_id`. Otherwise run `terraform import 'module.ray_security.module.service_account.google_service_account.this' projects/PROJECT_ID/serviceAccounts/SERVICE_ACCOUNT_EMAIL` and apply again |
| `Custom project role ... already exists` | Another Ray Security integration reads this project. List each project in one integration only |

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Default | Required |
| ---- | ----------- | ------- | :------: |
| enable_access_logs | Let Ray Security read who opened or changed files. This opens every log in project_ids | `true` | no |
| enable_gcs | Let the service account read Cloud Storage in project_ids | `true` | no |
| gcs_bucket_names | Buckets in project_ids whose files Ray Security may read. Empty means all buckets | `[]` | no |
| project_id | ID of the project the service account is created in | n/a | yes |
| project_ids | IDs of the projects whose buckets Ray Security may read | n/a | yes |
| trusted_identities | Your Ray Security collectors, as shown on the setup screen. Only they can act as the service account | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| service_account_email | Email of the service account. Enter it on the Ray Security setup screen |
<!-- END_TF_DOCS -->
