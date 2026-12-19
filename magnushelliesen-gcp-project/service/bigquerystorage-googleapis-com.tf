resource "google_project_service" "bigquerystorage_googleapis_com" {
  project = "224115878061"
  service = "bigquerystorage.googleapis.com"
}
# terraform import google_project_service.bigquerystorage_googleapis_com 224115878061/bigquerystorage.googleapis.com
