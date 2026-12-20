variable "project_id" {
  type    = string
  default = "magnushelliesen-gcp-project"
}

variable "project_number" {
  type    = string
  default = "224115878061"
}

variable "cloud_run_image" {
  type        = string
  default     = "gcr.io/magnushelliesen-gcp-project/handwritten-digit-recognizer-app:latest"
  description = "Container image URI deployed to Cloud Run."
}

variable "cloud_run_allow_public_access" {
  type    = bool
  default = true
}
