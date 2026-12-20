resource "google_project_service" "datastore_googleapis_com" {
  project = var.project_number
  service = "datastore.googleapis.com"
}
# terraform import google_project_service.datastore_googleapis_com 224115878061/datastore.googleapis.com
