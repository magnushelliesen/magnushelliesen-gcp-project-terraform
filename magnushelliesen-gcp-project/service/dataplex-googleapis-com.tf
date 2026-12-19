resource "google_project_service" "dataplex_googleapis_com" {
  project = "224115878061"
  service = "dataplex.googleapis.com"
}
# terraform import google_project_service.dataplex_googleapis_com 224115878061/dataplex.googleapis.com
