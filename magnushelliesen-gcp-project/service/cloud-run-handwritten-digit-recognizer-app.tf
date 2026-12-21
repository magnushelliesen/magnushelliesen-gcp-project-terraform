resource "google_project_service" "cloud_run" {
  project = var.project_id
  service = "run.googleapis.com"
}

resource "google_service_account" "handwritten_digit_recognizer_app" {
  project      = var.project_id
  account_id   = "handwritten-digit-recognizer-a"
  display_name = "Handwritten Digit Recognizer"
}

resource "google_storage_bucket" "neural_network_pre_trained_migrated" {
  project                     = var.project_id
  name                        = "neural-network-pre-trained-migrated"
  location                    = "asia-east1"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
}

resource "google_storage_bucket" "neural_network_pre_trained" {
  project                     = var.project_id
  name                        = "neural-network-pre-trained"
  location                    = "asia-east1"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
}

resource "google_storage_bucket_iam_member" "neural_network_pre_trained_migrated_reader" {
  for_each = toset([
    "roles/storage.legacyBucketReader",
    "roles/storage.objectViewer",
  ])

  bucket = google_storage_bucket.neural_network_pre_trained_migrated.name
  role   = each.value
  member = "serviceAccount:${google_service_account.handwritten_digit_recognizer_app.email}"
}

resource "google_storage_bucket_iam_member" "neural_network_pre_trained_reader" {
  for_each = toset([
    "roles/storage.legacyBucketReader",
    "roles/storage.objectViewer",
  ])

  bucket = google_storage_bucket.neural_network_pre_trained.name
  role   = each.value
  member = "serviceAccount:${google_service_account.handwritten_digit_recognizer_app.email}"
}

resource "google_service_account_iam_member" "handwritten_digit_recognizer_app_act_as" {
  service_account_id = google_service_account.handwritten_digit_recognizer_app.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:terraform-github-actions@magnushelliesen-gcp-project.iam.gserviceaccount.com"
}

resource "google_service_account_iam_member" "app_release_act_as" {
  service_account_id = google_service_account.handwritten_digit_recognizer_app.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:app-release-github-actions@${var.project_id}.iam.gserviceaccount.com"
}

resource "google_cloud_run_v2_service" "handwritten_digit_recognizer_app" {
  depends_on = [
    google_project_service.cloud_run,
    google_service_account_iam_member.handwritten_digit_recognizer_app_act_as,
  ]

  name     = "handwritten-digit-recognizer-app"
  location = "asia-east1"
  project  = var.project_id

  ingress = "INGRESS_TRAFFIC_ALL"

  template {
    max_instance_request_concurrency = 50
    service_account                  = google_service_account.handwritten_digit_recognizer_app.email
    session_affinity                 = true
    timeout                          = "20s"

    containers {
      image = var.cloud_run_image
      name  = "handwritten-digit-recognizer-app-1"

      env {
        name  = "MODEL_BUCKET"
        value = google_storage_bucket.neural_network_pre_trained_migrated.name
      }

      ports {
        name           = "http1"
        container_port = 8080
      }

      resources {
        cpu_idle = true

        limits = {
          cpu    = "1000m"
          memory = "500Mi"
        }

        startup_cpu_boost = true
      }

      startup_probe {
        tcp_socket {
          port = 8080
        }

        initial_delay_seconds = 0
        timeout_seconds       = 240
        period_seconds        = 240
        failure_threshold     = 1
      }
    }

    scaling {
      min_instance_count = 0
      max_instance_count = 20
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  deletion_protection = false

  lifecycle {
    ignore_changes = [template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_service_iam_member" "public" {
  count = var.cloud_run_allow_public_access ? 1 : 0

  project  = var.project_id
  location = google_cloud_run_v2_service.handwritten_digit_recognizer_app.location
  name     = google_cloud_run_v2_service.handwritten_digit_recognizer_app.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloud_run_v2_service_iam_member" "app_release" {
  project  = var.project_id
  location = google_cloud_run_v2_service.handwritten_digit_recognizer_app.location
  name     = google_cloud_run_v2_service.handwritten_digit_recognizer_app.name
  role     = "roles/run.developer"
  member   = "serviceAccount:app-release-github-actions@${var.project_id}.iam.gserviceaccount.com"
}

output "handwritten_digit_recognizer_app_url" {
  description = "URL of the deployed handwritten digit recognizer service."
  value       = google_cloud_run_v2_service.handwritten_digit_recognizer_app.uri
}

# terraform import google_cloud_run_v2_service.handwritten_digit_recognizer_app projects/magnushelliesen-gcp-project/locations/asia-east1/services/handwritten-digit-recognizer-app
