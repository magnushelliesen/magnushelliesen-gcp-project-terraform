resource "google_project_service" "apptopology_googleapis_com" {
  project = var.project_number
  service = "apptopology.googleapis.com"
}
# terraform import google_project_service.apptopology_googleapis_com 224115878061/apptopology.googleapis.com
