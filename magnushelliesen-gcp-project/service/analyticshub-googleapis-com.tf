resource "google_project_service" "analyticshub_googleapis_com" {
  project = var.project_number
  service = "analyticshub.googleapis.com"
}
# terraform import google_project_service.analyticshub_googleapis_com 224115878061/analyticshub.googleapis.com
