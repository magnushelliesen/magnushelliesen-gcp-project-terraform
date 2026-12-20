resource "google_project_service" "bigquery_googleapis_com" {
  project = var.project_number
  service = "bigquery.googleapis.com"
}
# terraform import google_project_service.bigquery_googleapis_com 224115878061/bigquery.googleapis.com
