resource "google_project_service" "storage_api_googleapis_com" {
  project = var.project_number
  service = "storage-api.googleapis.com"
}
# terraform import google_project_service.storage_api_googleapis_com 224115878061/storage-api.googleapis.com
