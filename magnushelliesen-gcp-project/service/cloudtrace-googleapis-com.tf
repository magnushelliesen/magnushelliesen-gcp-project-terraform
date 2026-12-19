resource "google_project_service" "cloudtrace_googleapis_com" {
  project = "224115878061"
  service = "cloudtrace.googleapis.com"
}
# terraform import google_project_service.cloudtrace_googleapis_com 224115878061/cloudtrace.googleapis.com
