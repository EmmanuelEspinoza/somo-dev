/* ------------------------- Terraform Cloud Storage ------------------------ */
resource "google_project" "terraform_state_management" {
  name            = "Terraform Backend"
  project_id      = "terraform-backend-wayak"
  folder_id       = google_folder.wayak_projects.name
  billing_account = var.billing_account_id
}

resource "google_project_service" "storage" {
  service = "storage.googleapis.com"
  project = google_project.terraform_state_management.id

  disable_on_destroy = false
}

resource "google_storage_bucket" "terraform_remote_backend" {
  name     = "terraform-backend-wayak-system"
  location = var.location
  project  = google_project.terraform_state_management.project_id

  force_destroy               = false
  public_access_prevention    = "enforced"
  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }
}