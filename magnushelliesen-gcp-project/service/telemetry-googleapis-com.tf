resource "google_project_service" "telemetry_googleapis_com" {
  project = "224115878061"
  service = "telemetry.googleapis.com"
}
# terraform import google_project_service.telemetry_googleapis_com 224115878061/telemetry.googleapis.com
