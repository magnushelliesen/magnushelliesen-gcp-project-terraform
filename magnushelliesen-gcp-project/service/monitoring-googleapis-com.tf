resource "google_project_service" "monitoring_googleapis_com" {
  project = var.project_number
  service = "monitoring.googleapis.com"
}
# terraform import google_project_service.monitoring_googleapis_com 224115878061/monitoring.googleapis.com
