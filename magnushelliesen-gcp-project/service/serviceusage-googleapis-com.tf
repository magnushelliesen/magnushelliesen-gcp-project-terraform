resource "google_project_service" "serviceusage_googleapis_com" {
  project = var.project_number
  service = "serviceusage.googleapis.com"
}
# terraform import google_project_service.serviceusage_googleapis_com 224115878061/serviceusage.googleapis.com
