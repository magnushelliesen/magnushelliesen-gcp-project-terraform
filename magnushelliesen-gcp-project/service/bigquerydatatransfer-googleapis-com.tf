resource "google_project_service" "bigquerydatatransfer_googleapis_com" {
  project = var.project_number
  service = "bigquerydatatransfer.googleapis.com"
}
# terraform import google_project_service.bigquerydatatransfer_googleapis_com 224115878061/bigquerydatatransfer.googleapis.com
