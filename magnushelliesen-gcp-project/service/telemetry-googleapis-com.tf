resource "google_project_service" "telemetry_googleapis_com" {
  project = var.project_number
  service = "telemetry.googleapis.com"
}
# terraform import google_project_service.telemetry_googleapis_com 224115878061/telemetry.googleapis.com
