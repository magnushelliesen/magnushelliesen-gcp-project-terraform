resource "google_project_service" "logging_googleapis_com" {
  project = var.project_number
  service = "logging.googleapis.com"
}
# terraform import google_project_service.logging_googleapis_com 224115878061/logging.googleapis.com
