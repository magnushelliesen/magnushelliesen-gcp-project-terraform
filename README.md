# magnushelliesen-gcp-project-terraform

Terraform repository for managing the `magnushelliesen-gcp-project` Google Cloud project.

## GitHub Actions

Pull requests run Terraform formatting, backend-free initialization, and validation without GCP credentials. Pushes to `main` run `terraform plan`, upload the plan, and apply it through the `production` GitHub environment.

The workflow authenticates with Workload Identity Federation using:

- Workload Identity Pool: `github-pool`
- Provider: `github-provider`
- Service account: `terraform-github-actions@magnushelliesen-gcp-project.iam.gserviceaccount.com`
- State bucket: `magnushelliesen-gcp-project-tfstate-224115878061`

Create the `production` GitHub environment and add protected reviewers if apply approval is required. Do not store GCP credentials or service-account keys as GitHub secrets.

## GitHub Actions variables

Add these repository variables under **Settings > Secrets and variables > Actions > Variables**:

| Name | Value |
| --- | --- |
| `GCP_WORKLOAD_IDENTITY_PROVIDER` | `projects/224115878061/locations/global/workloadIdentityPools/github-pool/providers/github-provider` |
| `GCP_TERRAFORM_PLAN_SERVICE_ACCOUNT` | `terraform-plan-github-actions@magnushelliesen-gcp-project.iam.gserviceaccount.com` |
| `GCP_TERRAFORM_APPLY_SERVICE_ACCOUNT` | `terraform-github-actions@magnushelliesen-gcp-project.iam.gserviceaccount.com` |

## Terraform roots

The repository uses separate Terraform state roots for independent lifecycle boundaries:

```text
magnushelliesen-gcp-project/
├── bootstrap/  # State bucket, WIF, GitHub Actions service account, and bootstrap IAM
├── iam/        # Project IAM bindings
└── service/    # Enabled Google Cloud services
```

Run each root independently from the repository root:

```bash
terraform -chdir=magnushelliesen-gcp-project/bootstrap init
terraform -chdir=magnushelliesen-gcp-project/bootstrap plan

terraform -chdir=magnushelliesen-gcp-project/iam init
terraform -chdir=magnushelliesen-gcp-project/iam plan

terraform -chdir=magnushelliesen-gcp-project/service init
terraform -chdir=magnushelliesen-gcp-project/service plan
```

The remote state prefixes are `bootstrap`, `iam`, and `service` in the GCS state bucket.

## Local usage

No environment file is required for local Terraform commands. The project ID, project number, state bucket, and state prefixes have defaults in the repository:

```bash
terraform -chdir=magnushelliesen-gcp-project/bootstrap init
terraform -chdir=magnushelliesen-gcp-project/bootstrap plan

terraform -chdir=magnushelliesen-gcp-project/iam init
terraform -chdir=magnushelliesen-gcp-project/iam plan

terraform -chdir=magnushelliesen-gcp-project/service init
terraform -chdir=magnushelliesen-gcp-project/service plan
```

No environment file is needed.

If local Terraform fails while accessing the GCS backend, make sure your Application Default Credentials use this project as their quota project:

```bash
gcloud auth application-default set-quota-project magnushelliesen-gcp-project
```

This only affects local ADC quota attribution; it does not change the Terraform target project. GitHub Actions uses Workload Identity Federation and is unaffected.

GitHub Actions currently manages the `service` root. Run `bootstrap` and `iam` locally until their workflows are added.

Planen er å migrere [nevral nett-app](https://github.com/magnushelliesen/handwritten-digit-recognizer-app)'en til dette prosjektet, og sette opp GitHub actions med `terraform plan` og `apply`.
Den kjører per nå på [Google Cloud](https://handwritten-digit-recognizer-app-569320861368.asia-east1.run.app/) Run hostet i et annet prosjekt.
Tanken er at det er enklere å Terraforme et GCP prosjekt fra start, i stedet for å migrere noe som er ClickOps'et en stund.
