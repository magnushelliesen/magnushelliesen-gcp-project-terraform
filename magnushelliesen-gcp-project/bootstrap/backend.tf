terraform {
  backend "gcs" {
    bucket = "magnushelliesen-gcp-project-tfstate-224115878061"
    prefix = "bootstrap"
  }
}
