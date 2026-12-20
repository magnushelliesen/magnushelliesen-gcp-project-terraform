resource "google_project_service" "bigqueryreservation_googleapis_com" {
  project = var.project_number
  service = "bigqueryreservation.googleapis.com"
}
# terraform import google_project_service.bigqueryreservation_googleapis_com 224115878061/bigqueryreservation.googleapis.com
