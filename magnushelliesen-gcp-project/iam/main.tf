resource "google_project_iam_member" "owner" {
  project = var.project_number
  role    = "roles/owner"
  member  = "user:magnus.helliesen@gmail.com"
}

# terraform import google_project_iam_member.owner "224115878061 roles/owner user:magnus.helliesen@gmail.com"
