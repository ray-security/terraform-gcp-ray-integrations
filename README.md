# Ray Security Google Cloud integration

Creates the service account Ray Security uses to read your Google Cloud projects. The account is yours, it can only
read, and it has no key. The module lets only your own Ray Security collectors act as it, with tokens that last one
hour. You run the module with your own Google credentials; Ray Security never receives them.

| Part | Where | What it gives |
|---|---|---|
| Service account `ray-security` | `project_id` | an identity that only the collectors in `trusted_identities` can use |
| Cloud Storage access (`enable_gcs`, on by default) | every project in `project_ids` | read access to buckets, files, IAM policies and audit logs |

The roles granted on each project:

| Role | What Ray Security reads with it |
|---|---|
| `roles/storage.bucketViewer`, `roles/storage.objectViewer` | buckets and files |
| `roles/iam.securityReviewer` | who has access, and the project's service accounts |
| `roles/iam.viewer` | the deny policies that take access away |
| `roles/orgpolicy.policyViewer` | whether your organization blocks public access to buckets |
| `roles/logging.privateLogViewer` | who opened or changed files, once you [turn on Data Access audit logs](https://docs.cloud.google.com/logging/docs/audit/configure-data-access) for Cloud Storage; Google charges for storing them |
| `roles/serviceusage.serviceUsageConsumer` | nothing more: it lets those logs be read on your project's own quota |

The module also turns on the APIs these reads need: Cloud Identity, Cloud Resource Manager, IAM, IAM Service Account
Credentials, Organization Policy and Cloud Storage in `project_id`, and Cloud Logging in every project in `project_ids`.
`terraform destroy` leaves them on, because other software in your projects may use them.

---

## Step 1: install Terraform (1.11 or later)

- **macOS:** `brew install hashicorp/tap/terraform`
- **Windows** (PowerShell): `winget install --id Hashicorp.Terraform -e`, then reopen PowerShell
- **Linux:** follow <https://developer.hashicorp.com/terraform/install>
- **Cloud Shell:** it is signed in to Google Cloud already but has no Terraform. Install it in your home folder:

```sh
curl -fsSLO https://releases.hashicorp.com/terraform/1.11.4/terraform_1.11.4_linux_amd64.zip
unzip terraform_1.11.4_linux_amd64.zip -d ~/bin && export PATH=~/bin:$PATH
```

Check with `terraform version`. Use Terraform, not OpenTofu: `tofu` looks modules up in its own registry, where this
module is not published.

## Step 2: sign in to Google Cloud

Skip this in Cloud Shell. Elsewhere, install the [Google Cloud CLI](https://docs.cloud.google.com/sdk/docs/install), then:

```sh
gcloud auth application-default login
```

You need permission to create service accounts, turn on APIs and change IAM on the projects, such as Owner.

## Step 3: create `main.tf`

Copy the file from the Ray Security setup screen into an empty folder. It has your values filled in and looks like this:

```hcl
provider "google" {
  project = "my-project-id"
}

module "ray_security" {
  source  = "ray-security/ray-integrations/gcp"
  version = "~> 1.0"

  project_id         = "my-project-id"
  project_ids        = ["my-project-id", "my-other-project-id"]
  trusted_identities = ["principal://iam.googleapis.com/projects/..."]
  enable_gcs         = true
}

output "service_account_email" {
  value = module.ray_security.service_account_email
}
```

Terraform records what it created in a state file, `terraform.tfstate`, in the same folder. It needs that file to
change or remove the access later. To keep it in a bucket your team shares, add this block to `main.tf`. Do this in Cloud
Shell too, because Google deletes a Cloud Shell home folder after 120 days without use:

```hcl
terraform {
  backend "gcs" {
    bucket = "my-terraform-state"
    prefix = "ray-security"
  }
}
```

## Step 4: apply

```sh
terraform init
terraform apply
```

Read the plan before you answer `yes`. Then enter the `service_account_email` it prints on the setup screen and test
the connection. New access can take a few minutes to work.

## Optional: access granted above the projects

Access granted on a folder or on the organization, and the deny policies and principal access boundaries set there, count
in Ray Security only after an Organization Administrator runs:

```sh
for role in roles/iam.securityReviewer roles/iam.viewer roles/resourcemanager.organizationViewer; do
  gcloud organizations add-iam-policy-binding ORGANIZATION_ID \
    --member "serviceAccount:SERVICE_ACCOUNT_EMAIL" \
    --role "$role"
done
```

| Role on the organization | What Ray Security reads with it |
|---|---|
| `roles/iam.securityReviewer` | who has access through a folder or the organization, and the roles your organization defines |
| `roles/iam.viewer` | the deny policies and principal access boundaries that take access away |
| `roles/resourcemanager.organizationViewer` | your organization's main domain, to tell whom a boundary covers |

Security Reviewer is also needed if a project uses roles that your organization defines. Without it, Ray Security shows no
access at all for that project. Without the other two, Ray Security can show access that Google refuses.

## Update or remove

When you add or remove a project, or Ray Security adds a collector, replace `main.tf` in the same folder with the new
one from the setup screen, keep your `backend` block, and run `terraform init -upgrade`, then `terraform apply`. Before you
delete a project in Google Cloud, remove it from `main.tf` and apply.

An identity that is no longer in `trusted_identities` loses its access, and so does one that was given Workload Identity
User on the account by hand. Other roles given on the account by hand are not checked.

To stop using Ray Security, run `terraform destroy` in the same folder. It removes the account and the
roles the module granted. If you granted the optional roles on the organization, remove them first with
`gcloud organizations remove-iam-policy-binding` and the same options.

## Troubleshooting

| Message | What it means | Fix |
|---|---|---|
| `Unsupported Terraform Core version` | Terraform is older than 1.11 | Install 1.11 or later (step 1) |
| `API has not been used in project ... or it is disabled` | An API was turned on moments ago | Wait a few minutes and run `terraform apply` again |
| `One or more users named in the policy do not belong to a permitted customer` | Your organization limits which domains can be granted access | Allow Ray Security's organization in that policy. Ask Ray Security for its ID |
| `Service account ray-security already exists` | The account is missing from the state file, or another Ray Security integration uses it | If another integration uses it, list a different project first. Otherwise run `terraform import 'module.ray_security.module.reader_account.google_service_account.this' projects/PROJECT_ID/serviceAccounts/SERVICE_ACCOUNT_EMAIL`, then apply again |

## Inputs

| Name | Description | Default |
|---|---|---|
| `project_id` | ID of the project the reader account is created in | required |
| `project_ids` | IDs of the projects Ray Security may read | required |
| `trusted_identities` | your Ray Security collectors, as `principal://` names from the setup screen; groups of identities are refused | required |
| `enable_gcs` | let the reader account read Cloud Storage in `project_ids` | `true` |

## Outputs

| Name | Description |
|---|---|
| `service_account_email` | email of the reader account, for the Ray Security setup screen |

## Submodules

| Module | Creates |
|---|---|
| [`modules/reader-account`](modules/reader-account) | the service account, the identities that may act as it, and the APIs its calls need |
| [`modules/gcs-access`](modules/gcs-access) | the read-only roles for Cloud Storage on each project, and Cloud Logging turned on there |
