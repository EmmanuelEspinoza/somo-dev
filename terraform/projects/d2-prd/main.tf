terraform {
  backend "gcs" {
    bucket = "terraform-backend-wayak-system"
    prefix = "d2-prd"
  }
  required_version = ">= 1.3"

  required_providers {
    google = ">= 6.0"
  }
}

provider "google" {
  project = var.project
  region  = var.location
}

/* --------------------------- Diligence Square - Production --------------------------- */
resource "google_project" "d2_prd" {
  name            = var.project_name
  project_id      = var.project
  folder_id       = var.project_folder_id
  billing_account = var.billing_account_id
}