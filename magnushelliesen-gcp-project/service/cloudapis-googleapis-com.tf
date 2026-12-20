resource "google_project_service" "cloudapis_googleapis_com" {
  project = var.project_number
  service = "cloudapis.googleapis.com"
}
# terraform import google_project_service.cloudapis_googleapis_com 224115878061/cloudapis.googleapis.com
