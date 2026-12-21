locals {
  project_id     = var.project_id
  project_number = var.project_number
  repository     = var.repository
}

resource "google_storage_bucket" "terraform_state" {
  name                        = "magnushelliesen-gcp-project-tfstate-224115878061"
  location                    = "EUROPE-NORTH1"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }
}

resource "google_service_account" "github_actions_plan" {
  account_id   = "terraform-plan-github-actions"
  display_name = "Terraform Plan GitHub Actions"
  project      = local.project_id
}

resource "google_service_account" "github_actions_apply" {
  account_id   = "terraform-github-actions"
  display_name = "Terraform Apply GitHub Actions"
  project      = local.project_id
}

resource "google_service_account" "github_app_release" {
  account_id   = "app-release-github-actions"
  display_name = "App Release GitHub Actions"
  project      = local.project_id
}

resource "google_iam_workload_identity_pool" "github" {
  project                   = local.project_id
  workload_identity_pool_id = "github-pool"
  display_name              = "GitHub Actions"
}

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = local.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-provider"
  display_name                       = "GitHub"

  attribute_mapping = {
    "google.subject"             = "assertion.sub"
    "attribute.actor"            = "assertion.actor"
    "attribute.repository"       = "assertion.repository"
    "attribute.repository_owner" = "assertion.repository_owner"
    "attribute.ref"              = "assertion.ref"
    "attribute.event_name"       = "assertion.event_name"
    "attribute.plan"             = "assertion.event_name == 'push' && assertion.ref == 'refs/heads/main' ? 'true' : 'false'"
    "attribute.apply"            = "assertion.event_name == 'push' && assertion.ref == 'refs/heads/main' ? 'true' : 'false'"
  }

  attribute_condition = "attribute.repository=='${local.repository}' && attribute.event_name=='push' && attribute.ref=='refs/heads/main'"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account_iam_member" "github_plan" {
  service_account_id = google_service_account.github_actions_plan.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/projects/${local.project_number}/locations/global/workloadIdentityPools/${google_iam_workload_identity_pool.github.workload_identity_pool_id}/attribute.plan/true"
}

resource "google_service_account_iam_member" "github_apply" {
  service_account_id = google_service_account.github_actions_apply.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/projects/${local.project_number}/locations/global/workloadIdentityPools/${google_iam_workload_identity_pool.github.workload_identity_pool_id}/attribute.apply/true"
}

resource "google_iam_workload_identity_pool_provider" "github_app" {
  project                            = local.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-app-provider"
  display_name                       = "GitHub App Releases"

  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }

  attribute_condition = "assertion.repository=='magnushelliesen/handwritten-digit-recognizer-app' && assertion.ref=='refs/heads/main' && assertion.event_name=='workflow_dispatch' && assertion.workflow_ref=='magnushelliesen/handwritten-digit-recognizer-app/.github/workflows/release_migrated.yml@refs/heads/main'"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account_iam_member" "github_app_release" {
  service_account_id = google_service_account.github_app_release.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/projects/${local.project_number}/locations/global/workloadIdentityPools/${google_iam_workload_identity_pool.github.workload_identity_pool_id}/attribute.repository/magnushelliesen/handwritten-digit-recognizer-app"
}

resource "google_artifact_registry_repository_iam_member" "github_app_release_writer" {
  project    = local.project_id
  location   = "us"
  repository = "gcr.io"
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.github_app_release.email}"
}

resource "google_project_iam_member" "github_plan_browser" {
  project = local.project_id
  role    = "roles/browser"
  member  = "serviceAccount:${google_service_account.github_actions_plan.email}"
}

resource "google_project_iam_member" "github_apply_browser" {
  project = local.project_id
  role    = "roles/browser"
  member  = "serviceAccount:${google_service_account.github_actions_apply.email}"
}

resource "google_project_iam_member" "github_plan_run_viewer" {
  project = local.project_id
  role    = "roles/run.viewer"
  member  = "serviceAccount:${google_service_account.github_actions_plan.email}"
}

resource "google_project_iam_member" "github_plan_service_account_viewer" {
  project = local.project_id
  role    = "roles/iam.serviceAccountViewer"
  member  = "serviceAccount:${google_service_account.github_actions_plan.email}"
}

resource "google_project_iam_member" "github_plan_service_usage_viewer" {
  project = local.project_id
  role    = "roles/serviceusage.serviceUsageViewer"
  member  = "serviceAccount:${google_service_account.github_actions_plan.email}"
}

resource "google_project_iam_custom_role" "storage_bucket_plan" {
  project     = local.project_id
  role_id     = "terraformStorageBucketPlan"
  title       = "Terraform Storage Bucket Plan"
  permissions = ["storage.buckets.get", "storage.buckets.getIamPolicy"]
}

resource "google_project_iam_custom_role" "storage_bucket_apply" {
  project = local.project_id
  role_id = "terraformStorageBucketApply"
  title   = "Terraform Storage Bucket Apply"
  permissions = [
    "storage.buckets.create",
    "storage.buckets.delete",
    "storage.buckets.get",
    "storage.buckets.getIamPolicy",
    "storage.buckets.setIamPolicy",
    "storage.buckets.update",
  ]
}

resource "google_project_iam_member" "github_plan_storage_bucket" {
  project = local.project_id
  role    = google_project_iam_custom_role.storage_bucket_plan.name
  member  = "serviceAccount:${google_service_account.github_actions_plan.email}"
}

resource "google_project_iam_member" "github_apply_storage_bucket" {
  project = local.project_id
  role    = google_project_iam_custom_role.storage_bucket_apply.name
  member  = "serviceAccount:${google_service_account.github_actions_apply.email}"
}

resource "google_project_iam_member" "github_apply_service_usage_admin" {
  project = local.project_id
  role    = "roles/serviceusage.serviceUsageAdmin"
  member  = "serviceAccount:${google_service_account.github_actions_apply.email}"
}

resource "google_project_iam_member" "github_apply_run_admin" {
  project = local.project_id
  role    = "roles/run.admin"
  member  = "serviceAccount:${google_service_account.github_actions_apply.email}"
}

resource "google_project_iam_member" "github_apply_artifact_registry_reader" {
  project = local.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.github_actions_apply.email}"
}

resource "google_project_iam_member" "github_apply_service_account_admin" {
  project = local.project_id
  role    = "roles/iam.serviceAccountAdmin"
  member  = "serviceAccount:${google_service_account.github_actions_apply.email}"
}

resource "google_storage_bucket_iam_member" "github_plan_state" {
  bucket = google_storage_bucket.terraform_state.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.github_actions_plan.email}"
}

resource "google_storage_bucket_iam_member" "github_apply_state" {
  bucket = google_storage_bucket.terraform_state.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.github_actions_apply.email}"
}
