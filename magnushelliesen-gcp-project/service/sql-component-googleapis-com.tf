resource "google_project_service" "sql_component_googleapis_com" {
  project = var.project_number
  service = "sql-component.googleapis.com"
}
# terraform import google_project_service.sql_component_googleapis_com 224115878061/sql-component.googleapis.com
