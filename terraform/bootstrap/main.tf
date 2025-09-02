terraform {
  backend "gcs" {
    bucket = "terraform-backend-wayak-system"
    prefix = "organisation"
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

provider "google" {
  alias                 = "google_user_project_override"
  project               = var.project
  region                = var.location
  billing_project       = var.project
  user_project_override = true
}

/* ------------------------ Set up Bootstrap project ------------------------ */
resource "google_project" "bootstrap" {
  name            = var.project_name
  project_id      = var.project
  billing_account = var.billing_account_id
  org_id          = var.organisation_id
}

/* ----------- Set up the organisation, billing, and parent folder ---------- */
resource "google_folder" "wayak_projects" {
  display_name        = "Wayak System"
  parent              = "organizations/${var.organisation_id}"
  deletion_protection = false
}
