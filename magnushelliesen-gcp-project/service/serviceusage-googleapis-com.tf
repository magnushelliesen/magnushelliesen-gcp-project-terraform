resource "google_project_service" "serviceusage_googleapis_com" {
  project = "224115878061"
  service = "serviceusage.googleapis.com"
}
# terraform import google_project_service.serviceusage_googleapis_com 224115878061/serviceusage.googleapis.com
