resource "google_project_service" "datastore_googleapis_com" {
  project = "224115878061"
  service = "datastore.googleapis.com"
}
# terraform import google_project_service.datastore_googleapis_com 224115878061/datastore.googleapis.com
