resource "google_project_service" "servicemanagement_googleapis_com" {
  project = var.project_number
  service = "servicemanagement.googleapis.com"
}
# terraform import google_project_service.servicemanagement_googleapis_com 224115878061/servicemanagement.googleapis.com
