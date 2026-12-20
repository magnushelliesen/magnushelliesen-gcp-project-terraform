resource "google_project_service" "bigquerymigration_googleapis_com" {
  project = var.project_number
  service = "bigquerymigration.googleapis.com"
}
# terraform import google_project_service.bigquerymigration_googleapis_com 224115878061/bigquerymigration.googleapis.com
