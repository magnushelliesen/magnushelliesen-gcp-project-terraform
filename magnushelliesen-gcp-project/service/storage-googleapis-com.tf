resource "google_project_service" "storage_googleapis_com" {
  project = var.project_number
  service = "storage.googleapis.com"
}
# terraform import google_project_service.storage_googleapis_com 224115878061/storage.googleapis.com
