resource "google_project_service" "dataform_googleapis_com" {
  project = "224115878061"
  service = "dataform.googleapis.com"
}
# terraform import google_project_service.dataform_googleapis_com 224115878061/dataform.googleapis.com
